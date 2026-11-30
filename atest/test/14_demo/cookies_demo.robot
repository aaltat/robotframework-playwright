*** Settings ***
Library             Browser
Library             Dialogs
Resource            ../variables.resource

Suite Setup         New Browser    ${BROWSER}    headless=${DEMO_HEADLESS}
Suite Teardown      Close Browser    ALL
Test Setup          New Context    viewport={'width': 1280, 'height': 720}
Test Teardown       Close Context

*** Variables ***
${SHOP} =               http://${SERVER}
${DEMO_PAUSE} =         ${True}
${DEMO_HEADLESS} =      ${False}

*** Test Cases ***
Session Expires The Old Way
    Accept Cookie Banner
    Login As    jane
    Log Cookies The Browser Sends
    Delete All Cookies
    Reload
    Get Url    contains    /robocon-login.html
    Get Element Count    id=cookie-banner    ==    1
    Log Cookies The Browser Sends
    Take Screenshot    EMBED

Session Expires
    Demo Pause    Next: Delete All Cookies name=session_id deletes only the session cookie.
    Accept Cookie Banner
    Login As    jane
    Log Cookies The Browser Sends
    Delete All Cookies    name=session_id
    Reload
    Get Url    contains    /robocon-login.html
    Get Element Count    id=cookie-banner    ==    0
    Log Cookies The Browser Sends
    Take Screenshot    EMBED

*** Keywords ***
Accept Cookie Banner
    New Page    ${SHOP}/robocon-login.html
    Click    id=accept-cookies
    Get Element Count    id=cookie-banner    ==    0

Login As
    [Arguments]    ${username}
    Fill Text    id=username    ${username}
    Click    id=login
    Get Text    id=welcome    ==    Welcome, ${username}

Log Cookies The Browser Sends
    ${cookies} =    Get Cookies    urls=${SHOP}
    Log    Cookies sent to ${SHOP}: ${{ ", ".join(c["name"] for c in $cookies) or "none" }}

Demo Pause
    [Arguments]    ${caption}
    IF    ${DEMO_PAUSE}    Pause Execution    ${caption}
