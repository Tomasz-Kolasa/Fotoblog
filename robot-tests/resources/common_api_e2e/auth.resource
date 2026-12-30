*** Settings ***

Library    RequestsLibrary
Library    Collections
Library    String
Resource    urls.resource
Resource    variables.resource

*** Variables ***
${BEARER_TOKEN}    ${EMPTY}


*** Keywords ***
Ensure Test User Exists
    [Documentation]    Testing the application requires a test user to exist.
    ...    This keyword ensures that the test user exists by attempting to log in with first-time login credentials.
    ...    If the login is successful, it registers the user and activates the account via Mailpit.

    # 1. try login first-time-user via API with first time login credentials (username and password)
    ${prev_log_level}    Set Log Level    NONE
    TRY
        ${token_or_empty}=    Login User    ${FIRST_TIME_LOGIN_CREDS_LOGIN.value}    ${FIRST_TIME_LOGIN_CREDS_PASSWORD.value}
    FINALLY
        Set Log Level    ${prev_log_level}
    END

    # 2. if login wasn't successful, regular user is probably registered already, so we can skip registration and activation
    IF    $token_or_empty == ''
        Log    Test user already exists. Skipping registration.
        RETURN
    END

    # 3. if first-time-user login was successful, the user does not exist - we need to register them (and activate via Mailpit)
    ${status_code}=    Register User    ${USERNAME.value}    ${PASSWORD.value}    ${USER_EMAIL_ADDRESS}    ${token_or_empty}
    Should Be Equal As Strings    ${status_code}    200    msg=User registration failed. Status code: ${status_code}

    Confirm User Registration Via Mailpit


Confirm User Registration Via Mailpit
    [Documentation]    Confirms the registration of the test user by checking the Mailpit inbox for the confirmation email and activating the account.
    ${confirmation_token}=    Get Confirmation Token From Mailpit
    Should Not Be Empty    ${confirmation_token}    No confirmation email or token found in Mailpit for user '${USER_EMAIL_ADDRESS}'.
    Log    Confirmation token found: ${confirmation_token}
    Activate User Account    ${confirmation_token}


Activate User Account
    [Documentation]    Activates the user account using the confirmation token.
    [Arguments]    ${confirmation_token}

    ${params}    Create Dictionary    Email=${USER_EMAIL_ADDRESS}    Token=${confirmation_token}
    ${headers}   Create Dictionary    Content-Type=application/json

    ${response}    POST    ${BASE_URL}${ACTIVATE_ACCOUNT_ENDPOINT}    json=${params}    headers=${headers}
    Should Be Equal As Strings    ${response.status_code}    200    msg=Account activation failed. Response: ${response.text}    


Get Confirmation Token From Mailpit
    [Documentation]    Retrieves the confirmation token from the Mailpit inbox for the test user. Returns the token if found, or an empty string if not found.

    ${response}=    GET    ${MAILPIT_URL}${MAILPIT_LAST_MESSAGE_ENDPOINT}
    Should Be Equal As Strings    ${response.status_code}    200

    # 1. Validate JSON structure and extract relevant fields
    ${json_data}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json_data}    To
    Dictionary Should Contain Key    ${json_data}    Text

    # 2. Validate recipient address
    ${to_list}=    Get From Dictionary    ${json_data}    To
    ${actual_email}=    Get From Dictionary    ${to_list[0]}    Address
    Should Be Equal As Strings    ${actual_email}    ${USER_EMAIL_ADDRESS}

    # 3. Extract activation link using regex
    ${text}=    Get From Dictionary    ${json_data}    Text
    ${escaped_host}=    Evaluate    re.escape(r'${E2E_BASE_URL}')    modules=re
    ${pattern}=    Set Variable    (?i)${escaped_host}/confirm-email/[^\\s/]+/[0-9a-f-]{36}
    ${matches}=    Get Regexp Matches    ${text}    ${pattern}

    ${match_count}=    Get Length    ${matches}
    IF    ${match_count} == 0
        Log    Activation link not found in email body.    level=WARN
        RETURN    ${EMPTY}
    END

    ${link}=    Set Variable    ${matches[0]}
    Should Contain    ${link}    ${USER_EMAIL_ADDRESS}    msg=Activation link does not include expected user email

    # 4. Extract and validate the token
    ${parts}=    Split String    ${link}    /
    ${token}=    Set Variable    ${parts[-1]}
    Should Match Regexp    ${token}    (?i)^[0-9a-f-]{36}$    msg=Token does not match expected format

    RETURN    ${token}

    
Register User
    [Documentation]    Registers a new user via the API. Returns the response status code.
    [Arguments]    ${username}    ${password}    ${email}    ${token}

    ${params}    Create Dictionary    userName=${username}    password=${password}    email=${email}    confirmPassword=${password}
    ${headers}   Create Dictionary    Content-Type=application/json    Authorization=Bearer ${token}

    ${prev_log_level}    Set Log Level    NONE
    TRY
    ${response}    POST    ${BASE_URL}${REGISTER_ENDPOINT}    json=${params}    headers=${headers}
    FINALLY
        Set Log Level    ${prev_log_level}
    END    
    
    RETURN    ${response.status_code}

    

Login And Set Bearer Token
    [Documentation]    Logs in to the API and retrieves the bearer token for authentication

    ${token_or_empty}=    Login User    ${USERNAME.value}    ${PASSWORD.value}
    Should Not Be Empty   ${token_or_empty}    The bearer token should not be empty after login
    Set Suite Variable    ${BEARER_TOKEN}    ${token_or_empty}


Login User
    [Documentation]    Logs in to the API using the provided username and password, returning the bearer token if successful, or an empty string if login fails.
    [Arguments]    ${username}    ${password}
    ${params}    Create Dictionary    userName=${username}    password=${password}
    ${headers}   Create Dictionary    Content-Type=application/json

    ${prev_log_level}    Set Log Level    NONE
    TRY
        ${response}    POST    ${BASE_URL}${LOGIN_ENDPOINT}    json=${params}    headers=${headers}    expected_status=any
    FINALLY
        Set Log Level    ${prev_log_level}
    END

    IF    ${response.status_code} == 200
        RETURN    ${response.json()['data']}
    ELSE
        Log    Login failed with status code: ${response.status_code}. Returning empty string.
        RETURN    ${EMPTY}
    END


Login User Set Bearer Token And Create API Session
    [Documentation]    Ensures that user exists and creates an API session and sets the bearer token for authentication
    ...   This keyword should be called in the Suite Setup of test suites that require authentication
    Ensure Test User Exists
    Login And Set Bearer Token
    Create Session    fotoblog    ${BASE_URL}    headers={"Authorization": "Bearer ${BEARER_TOKEN}"}