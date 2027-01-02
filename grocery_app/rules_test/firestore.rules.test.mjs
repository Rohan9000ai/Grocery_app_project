// Tests the REAL firestore.rules file against a fake Firestore (the emulator).
// Each test pretends to be a certain user and tries one read or write:
//   assertSucceeds = the rules must allow it
//   assertFails    = the rules must block it
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { collection, deleteDoc, doc, getDoc, getDocs, setDoc, updateDoc } from 'firebase/firestore';

const PROJECT_ID = 'demo-petal-market';
let testEnv;

// ---------- Sample data ----------

const userDoc = (name, role) => ({
  name,
  email: `${name.toLowerCase()}@example.com`,
  phone: '',
  role,
  addresses: [],
  createdAt: new Date(),
});

const validCategory = {
  name: 'Fresh fruits',
  mainImageUrl: 'https://example.com/fruits.jpg',
  displayOrder: 1,
  isActive: true,
};

const validBanner = {
  imageUrl: 'https://example.com/banner.jpg',
  title: 'Fresh & lovely.',
  subtitle: '',
  linkType: 'none',
  displayOrder: 1,
  isActive: true,
};

// ---------- Who is asking? ----------

const asGuest = () => testEnv.unauthenticatedContext().firestore();
const asCustomer = () => testEnv.authenticatedContext('cust1').firestore();
const asAdmin = () => testEnv.authenticatedContext('admin1').firestore();

before(async () => {
  // "emulators:exec" tells us where the emulator is through this variable.
  const [host, port] = (process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8080').split(':');

  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
      host,
      port: Number(port),
    },
  });
});

after(async () => {
  await testEnv.cleanup();
});

// Before every test: empty the database, then add the same starting data.
beforeEach(async () => {
  await testEnv.clearFirestore();
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'users', 'admin1'), userDoc('Admin', 'admin'));
    await setDoc(doc(db, 'users', 'cust1'), userDoc('Customer', 'customer'));
    await setDoc(doc(db, 'users', 'cust2'), userDoc('Other', 'customer'));
    await setDoc(doc(db, 'categories', 'c1'), validCategory);
    await setDoc(doc(db, 'banners', 'b1'), validBanner);
    await setDoc(doc(db, 'settings', 'app'), { deliveryFee: 150 });
    await setDoc(doc(db, 'products', 'p1'), { name: 'Strawberries' });
    await setDoc(doc(db, 'reports', 'r1'), { total: 1 });
    await setDoc(doc(db, 'carts', 'cust1'), { items: [] });
    await setDoc(doc(db, 'orders', 'o1'), { userId: 'cust1', status: 'placed', grandTotal: 500 });
    await setDoc(doc(db, 'orders', 'o2'), { userId: 'cust2', status: 'placed', grandTotal: 700 });
    await setDoc(doc(db, 'orders', 'o3'), { userId: 'cust1', status: 'packed', grandTotal: 300 });
  });
});

// ---------- Tests ----------

describe('Signed-out visitor', () => {
  it('cannot read the catalog', async () => {
    await assertFails(getDocs(collection(asGuest(), 'categories')));
    await assertFails(getDoc(doc(asGuest(), 'banners', 'b1')));
  });

  it('cannot read user profiles', async () => {
    await assertFails(getDoc(doc(asGuest(), 'users', 'cust1')));
  });
});

describe('Customer: read the store', () => {
  it('can read categories, banners, products and settings', async () => {
    await assertSucceeds(getDocs(collection(asCustomer(), 'categories')));
    await assertSucceeds(getDoc(doc(asCustomer(), 'banners', 'b1')));
    await assertSucceeds(getDoc(doc(asCustomer(), 'products', 'p1')));
    await assertSucceeds(getDoc(doc(asCustomer(), 'settings', 'app')));
  });
});

describe('Customer: admin writes are BLOCKED', () => {
  it('cannot create, edit or delete a category', async () => {
    const db = asCustomer();
    await assertFails(setDoc(doc(db, 'categories', 'new'), validCategory));
    await assertFails(updateDoc(doc(db, 'categories', 'c1'), { name: 'Hacked' }));
    await assertFails(deleteDoc(doc(db, 'categories', 'c1')));
  });

  it('cannot create, edit or delete a banner', async () => {
    const db = asCustomer();
    await assertFails(setDoc(doc(db, 'banners', 'new'), validBanner));
    await assertFails(updateDoc(doc(db, 'banners', 'b1'), { isActive: false }));
    await assertFails(deleteDoc(doc(db, 'banners', 'b1')));
  });

  it('cannot write settings, products or variants', async () => {
    const db = asCustomer();
    await assertFails(updateDoc(doc(db, 'settings', 'app'), { deliveryFee: 0 }));
    await assertFails(setDoc(doc(db, 'products', 'new'), { name: 'Free stuff' }));
    await assertFails(setDoc(doc(db, 'products', 'p1', 'variants', 'v1'), { price: 1 }));
  });

  it('cannot read reports', async () => {
    await assertFails(getDoc(doc(asCustomer(), 'reports', 'r1')));
  });
});

describe('Admin', () => {
  it('can create a valid category, then delete it', async () => {
    const db = asAdmin();
    await assertSucceeds(setDoc(doc(db, 'categories', 'new'), validCategory));
    await assertSucceeds(deleteDoc(doc(db, 'categories', 'new')));
  });

  it('cannot save a category without a picture', async () => {
    const broken = { ...validCategory, mainImageUrl: '' };
    await assertFails(setDoc(doc(asAdmin(), 'categories', 'new'), broken));
  });

  it('can create a valid banner', async () => {
    await assertSucceeds(setDoc(doc(asAdmin(), 'banners', 'new'), validBanner));
  });

  it('cannot save a banner with a made-up link type', async () => {
    const broken = { ...validBanner, linkType: 'hack' };
    await assertFails(setDoc(doc(asAdmin(), 'banners', 'new'), broken));
  });

  it('can read every user profile and the reports', async () => {
    await assertSucceeds(getDoc(doc(asAdmin(), 'users', 'cust1')));
    await assertSucceeds(getDoc(doc(asAdmin(), 'reports', 'r1')));
  });
});

describe('User profiles', () => {
  it('a new user can create their own profile as a customer', async () => {
    const db = testEnv.authenticatedContext('new1').firestore();
    await assertSucceeds(setDoc(doc(db, 'users', 'new1'), userDoc('Newbie', 'customer')));
  });

  it('nobody can sign up as an admin', async () => {
    const db = testEnv.authenticatedContext('new1').firestore();
    await assertFails(setDoc(doc(db, 'users', 'new1'), userDoc('Sneaky', 'admin')));
  });

  it('cannot create a profile for someone else', async () => {
    await assertFails(setDoc(doc(asCustomer(), 'users', 'new2'), userDoc('Fake', 'customer')));
  });

  it('can edit own name but NEVER own role', async () => {
    const db = asCustomer();
    await assertSucceeds(updateDoc(doc(db, 'users', 'cust1'), { name: 'New name' }));
    await assertFails(updateDoc(doc(db, 'users', 'cust1'), { role: 'admin' }));
  });

  it('cannot read or delete other profiles', async () => {
    await assertFails(getDoc(doc(asCustomer(), 'users', 'cust2')));
    await assertFails(deleteDoc(doc(asCustomer(), 'users', 'cust1')));
  });
});

describe('Carts and favorites', () => {
  it('owner can use their cart, others cannot see it', async () => {
    await assertSucceeds(setDoc(doc(asCustomer(), 'carts', 'cust1'), { items: [] }));
    await assertFails(getDoc(doc(testEnv.authenticatedContext('cust2').firestore(), 'carts', 'cust1')));
  });

  it('owner can save a favorite, others cannot', async () => {
    const path = ['users', 'cust1', 'favorites', 'p1'];
    await assertSucceeds(setDoc(doc(asCustomer(), ...path), { productId: 'p1' }));
    await assertFails(setDoc(doc(testEnv.authenticatedContext('cust2').firestore(), ...path), { productId: 'p1' }));
  });
});

describe('Orders', () => {
  it('customer can place an order for themselves', async () => {
    const order = { userId: 'cust1', status: 'placed', grandTotal: 100 };
    await assertSucceeds(setDoc(doc(asCustomer(), 'orders', 'new'), order));
  });

  it('customer cannot place an order for someone else', async () => {
    const order = { userId: 'cust2', status: 'placed', grandTotal: 100 };
    await assertFails(setDoc(doc(asCustomer(), 'orders', 'new'), order));
  });

  it('customer cannot place an order that is already delivered', async () => {
    const order = { userId: 'cust1', status: 'delivered', grandTotal: 100 };
    await assertFails(setDoc(doc(asCustomer(), 'orders', 'new'), order));
  });

  it('customer sees own orders only', async () => {
    await assertSucceeds(getDoc(doc(asCustomer(), 'orders', 'o1')));
    await assertFails(getDoc(doc(asCustomer(), 'orders', 'o2')));
  });

  it('customer can cancel an order that is not packed yet', async () => {
    const cancel = { status: 'cancelled', statusHistory: [], updatedAt: new Date() };
    await assertSucceeds(updateDoc(doc(asCustomer(), 'orders', 'o1'), cancel));
  });

  it('customer cannot cancel an order that is already packed', async () => {
    const cancel = { status: 'cancelled', statusHistory: [], updatedAt: new Date() };
    await assertFails(updateDoc(doc(asCustomer(), 'orders', 'o3'), cancel));
  });

  it('customer cannot mark an order delivered or change its total', async () => {
    const db = asCustomer();
    await assertFails(updateDoc(doc(db, 'orders', 'o1'), { status: 'delivered' }));
    await assertFails(updateDoc(doc(db, 'orders', 'o1'), { status: 'cancelled', grandTotal: 1 }));
  });

  it('admin can change the status, but nobody can delete an order', async () => {
    await assertSucceeds(updateDoc(doc(asAdmin(), 'orders', 'o1'), { status: 'confirmed' }));
    await assertFails(deleteDoc(doc(asAdmin(), 'orders', 'o1')));
  });
});

describe('Products and variants', () => {
  const validProduct = {
    name: 'Everyday Packet',
    nameLower: 'everyday packet',
    description: '',
    categoryId: 'c1', // the category seeded at the top of this file
    images: ['https://example.com/a.jpg'],
    isActive: true,
    minPrice: 150,
    totalStock: 240,
  };

  const validVariant = { label: '500g', weightGrams: 500, price: 350, stock: 80, isActive: true };

  it('admin can create a product and a size for it', async () => {
    const db = asAdmin();
    await assertSucceeds(setDoc(doc(db, 'products', 'new'), validProduct));
    await assertSucceeds(setDoc(doc(db, 'products', 'new', 'variants', 'v1'), validVariant));
  });

  it('a product must belong to an existing category', async () => {
    const broken = { ...validProduct, categoryId: 'does-not-exist' };
    await assertFails(setDoc(doc(asAdmin(), 'products', 'new'), broken));
  });

  it('a product cannot have more than 5 photos', async () => {
    const broken = { ...validProduct, images: Array(6).fill('https://example.com/x.jpg') };
    await assertFails(setDoc(doc(asAdmin(), 'products', 'new'), broken));
  });

  it('a size needs a price above zero and stock that is not negative', async () => {
    const db = asAdmin();
    await assertFails(setDoc(doc(db, 'products', 'p1', 'variants', 'v1'), { ...validVariant, price: 0 }));
    await assertFails(setDoc(doc(db, 'products', 'p1', 'variants', 'v2'), { ...validVariant, stock: -1 }));
  });

  it('a customer cannot create a product or a size', async () => {
    const db = asCustomer();
    await assertFails(setDoc(doc(db, 'products', 'new'), validProduct));
    await assertFails(setDoc(doc(db, 'products', 'p1', 'variants', 'v1'), validVariant));
  });
});