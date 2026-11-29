*** Settings ***
Library             Browser
Resource            ../variables.resource

Suite Setup         New Browser    ${BROWSER}    headless=${DEMO_HEADLESS}
Suite Teardown      Close Browser    ALL
Test Teardown       Close Context    ALL

*** Variables ***
${CHECKOUT_URL} =       ${ROOT_URL}robocon-tickets.html?ab=checkout
${DEMO_HEADLESS} =      ${False}

*** Test Cases ***
Variant Is Random
    FOR    ${visitor}    IN RANGE    1    5
        New Context    viewport={'width': 1280, 'height': 720}
        New Page    ${CHECKOUT_URL}
        ${variant} =    Get Attribute    body    data-variant
        Log    Visitor ${visitor} got variant ${variant}
        Take Screenshot    EMBED
        Close Context
    END

Evaluate JavaScript Is Too Late
    New Context    viewport={'width': 1280, 'height': 720}
    New Page    ${CHECKOUT_URL}
    ${picked} =    Get Attribute    body    data-variant
    ${wanted} =    Set Variable If    '${picked}' == 'A'    B    A
    Evaluate JavaScript    ${None}    () => localStorage.setItem('ab-checkout', '${wanted}')
    Get Attribute    body    data-variant    ==    ${picked}
    Log    The app picked ${picked} while it started; setting ${wanted} afterwards changed nothing.
    Take Screenshot    EMBED

Add Init Script Forces Variant B
    New Context    viewport={'width': 1280, 'height': 720}
    Add Init Script
    ...    (v) => localStorage.setItem('ab-checkout', v)
    ...    arg=B
    New Page    ${CHECKOUT_URL}
    Get Element    css=[data-variant="B"]
    Take Screenshot    EMBED
    Reload
    Get Element    css=[data-variant="B"]
    Log    Variant B before the app's own scripts ran, and again after Reload.
