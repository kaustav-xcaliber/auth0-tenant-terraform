exports.onExecuteCredentialsExchange = async (event, api) => {
  try {
    // event.client contains M2M application's details
    const metadata = event.client.metadata || {};
    // Use namespaced claims to avoid collisions
    const namespace = 'xcaliber-health';
    // Read from client_metadata (defined in Auth0 Dashboard or via Management API)
    const appType = metadata.app_type || 'UNKNOWN';
    if (appType === 'ROOT') {
      console.log("appType identified as ROOT")
      api.accessToken.setCustomClaim(`${namespace}.token.type`, appType);
      return;
    }
    const accountId = metadata.account_id || null;
    const tenantId = metadata.tenant_id || null;
    const instanceId = metadata.instance_id || null;
    const auth0OrgId = metadata.org_id || null;
    const name = metadata.name || null;
    const allowedScopes = metadata.allowed_scopes || null;
    const oldServiceAccountToken = metadata.old_service_account_token || null;

    // Optional unique token id
    const { randomUUID } = require('crypto');
    const tokenId = randomUUID();

    // Add claims to the issued access token

    const user = event.request?.body?.user;
    const tenantUrl = event.request?.body?.tenant_url;
    const custom_scope = event.request?.body?.custom_scope;
    api.accessToken.setCustomClaim(`${namespace}.token.user`, user);
    api.accessToken.setCustomClaim(`${namespace}.tenant.url`, tenantUrl);
    api.accessToken.setCustomClaim(`${namespace}.token.custom_scope`, custom_scope);
    if (accountId) api.accessToken.setCustomClaim(`${namespace}.account.id`, accountId);
    if (tenantId) api.accessToken.setCustomClaim(`${namespace}.tenant.id`, tenantId);
    if (instanceId) api.accessToken.setCustomClaim(`${namespace}.instance.id`, instanceId);
    if (auth0OrgId) api.accessToken.setCustomClaim(`${namespace}.auth0Org.id`, auth0OrgId);
    if (name) api.accessToken.setCustomClaim(`${namespace}.name`, name);
    if (oldServiceAccountToken) api.accessToken.setCustomClaim(`${namespace}.service-account.id`, oldServiceAccountToken);
    if (allowedScopes) api.accessToken.setCustomClaim(`${namespace}.allowedScopes`, allowedScopes);
    api.accessToken.setCustomClaim(`${namespace}.token.id`, tokenId);
    api.accessToken.setCustomClaim(`${namespace}.token.type`, appType);
    console.log(`Custom claims set for client ${event.client.client_id}`);
  } catch (err) {
    console.error('Failed to set custom claims:', err);
  }
};
