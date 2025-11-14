/**
 * @summary Formats a successful API response.
 * @param data The payload to be returned.
 * @param metadata Optional metadata, e.g., for pagination.
 * @returns A standardized success response object.
 */
export function successResponse<T>(data: T, metadata?: object) {
  return {
    success: true,
    data,
    ...(metadata && { metadata }),
  };
}

/**
 * @summary Formats an error API response.
 * @param message A descriptive error message.
 * @param code A unique error code or token.
 * @param details Optional additional details about the error.
 * @returns A standardized error response object.
 */
export function errorResponse(message: string, code: string, details?: any) {
  return {
    success: false,
    error: {
      code,
      message,
      ...(details && { details }),
    },
    timestamp: new Date().toISOString(),
  };
}
