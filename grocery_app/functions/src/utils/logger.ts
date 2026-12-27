import * as firebaseLogger from "firebase-functions/logger";

// A tiny logger. Messages appear in the Firebase console -> Functions -> Logs.
export const logger = {
  info(message: string, data?: Record<string, unknown>): void {
    firebaseLogger.info(message, data);
  },
  error(message: string, error?: unknown): void {
    firebaseLogger.error(message, error);
  },
};