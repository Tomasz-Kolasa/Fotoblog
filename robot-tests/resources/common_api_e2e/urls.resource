*** Variables ***
${BASE_URL}    %{API_BASE_URL}

${DELETE_TAG_ENDPOINT}      /Tags/Remove
${GET_ALL_TAGS_ENDPOINT}    /Tags/GetAll
${ADD_TAG_ENDPOINT}         /Tags/AddNew

${LOGIN_ENDPOINT}           /Auth/Login

${ADD_PHOTO_ENDPOINT}       /Photos/AddNew
${GET_ALL_PHOTOS_ENDPOINT}  /Photos/GetAll
${DELETE_PHOTO_ENDPOINT}    /Photos/Delete
${UPDATE_PHOTO_ENDPOINT}    /Photos/Update

${REGISTER_ENDPOINT}        /Auth/RegisterAdmin
${ACTIVATE_ACCOUNT_ENDPOINT}    /Auth/ConfirmEmail

${MAILPIT_URL}    %{MAILPIT_URL}
${MAILPIT_LAST_MESSAGE_ENDPOINT}    %{MAILPIT_LATEST_MESSAGE_ENDPOINT}
${E2E_BASE_URL}    %{E2E_BASE_URL}