/** Browser-only, transport-neutral provider management. No Node APIs or runtime module dependencies. */
import type { ProviderConfig, ProviderApi } from './providerConfig';
export interface ProviderManagerState {
    mode: 'providers' | 'legacy';
    revision: string;
    config?: ProviderConfig;
    diagnostics?: {
        message?: string;
        path?: string;
        code?: string;
    }[];
    status?: 'missing' | 'current' | 'stale';
    canInitialize?: boolean;
    error?: string;
    credentials?: Record<string, {
        hasSavedApiKey: boolean;
        headerNames: string[];
        revision: string;
    }>;
    refresh?: unknown;
}
export interface ProviderManagerController {
    destroy(): void;
    reload(): Promise<void>;
}
type Invoke = (action: string, payload?: any) => Promise<any>;
/** Best-effort protocol hint from an API link. The saved provider always stores an explicit protocol. */
export declare function detectProviderApi(baseURL: string): ProviderApi;
/** Turn a display name into a unique, schema-valid Provider ID. */
export declare function providerIdForName(name: string, existing: Record<string, unknown>): string;
/** Mount into an explicit host element; invoke may use local IPC or an authenticated remote transport. */
export declare function mountProviderManager(root: HTMLElement, invoke: Invoke, options?: {
    onChanged?: () => void;
}): ProviderManagerController;
export {};
//# sourceMappingURL=providerManagerUi.d.ts.map