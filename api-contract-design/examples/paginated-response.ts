// Reference Example: Shared Pagination Contract (NestJS & Angular)

export interface PaginationQuery {
  readonly page?: number;
  readonly limit?: number;
  readonly sort?: string;
}

export interface PaginationMeta {
  readonly total: number;
  readonly page: number;
  readonly limit: number;
  readonly totalPages: number;
}

export interface PaginatedResponse<T> {
  readonly data: readonly T[];
  readonly meta: PaginationMeta;
}
