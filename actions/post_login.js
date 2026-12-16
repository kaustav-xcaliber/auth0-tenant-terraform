/**
* Handler that will be called during the execution of a PostLogin flow.
*
* @param {Event} event - Details about the user and the context in which they are logging in.
* @param {PostLoginAPI} api - Interface whose methods can be used to change the behavior of the login.
*/
exports.onExecutePostLogin = async (event, api) => {
  const namespace = "https://hasura.io/jwt/claims";
  const metadata = event.client.metadata || {};
  const tenantId = metadata.tenant_id || null;
  const tokenType = metadata.app_type || 'UNKNOWN';
  const hasuraRole = tenantId || 'user';
  const xcUserId = event.user.app_metadata?.xc_user_id || 'UNKNOWN';


  api.accessToken.setCustomClaim(namespace, {
    'x-hasura-default-role': hasuraRole,
    'x-hasura-allowed-roles': [hasuraRole],
    'x-hasura-user-id': event.user.user_id,
    'xcaliber-health.token.type': tokenType,
    'xcaliber-health.user.id': xcUserId,
  });
  
  api.accessToken.setCustomClaim('xcaliber-health.token.type', tokenType);


  try {

    const claimsNamespace = 'https://xcaliber-health.com';

    if (tenantId) {
      api.accessToken.setCustomClaim(`${claimsNamespace}/tenantid`, tenantId);
    }

    api.accessToken.setCustomClaim(`${claimsNamespace}/token/type`, tokenType);

    xcUserId ? api.accessToken.setCustomClaim(`xcaliber-health.token.sub`,`${xcUserId}@user`) : console.log(`xcEntityId not populated for ${event.user.app_metadata?.xc_user_id}`)

  } catch (err) {
    console.error('Failed to set custom claims:', err);
  }
};

/**
* Handler that will be invoked when this action is resuming after an external redirect. If your
* onExecutePostLogin function does not perform a redirect, this function can be safely ignored.
*
* @param {Event} event - Details about the user and the context in which they are logging in.
* @param {PostLoginAPI} api - Interface whose methods can be used to change the behavior of the login.
*/
// exports.onContinuePostLogin = async (event, api) => {
// };