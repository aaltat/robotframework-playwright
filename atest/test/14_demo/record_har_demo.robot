*** Settings ***
Library             Browser
Library             OperatingSystem
Resource            ../variables.resource

Suite Setup         Open Browser For Recording
Suite Teardown      Close Browser    ALL

*** Variables ***
${TICKETS_URL} =        ${ROOT_URL}robocon-tickets.html
${DEMO_HEADLESS} =      ${False}

*** Test Cases ***
Record Everything
    Record Ticket Purchase    path=${OUTPUT_DIR}/har/full.har

Record Minimal
    Record Ticket Purchase    path=${OUTPUT_DIR}/har/minimal.har    mode=minimal

Record Only The Ticket API
    ${small} =    Record Ticket Purchase    path=${OUTPUT_DIR}/har/ticket-api.har
    ...    mode=minimal    urlFilter=**/api/tickets**
    ${full} =    Get File Size    ${OUTPUT_DIR}/har/full.har
    Should Be True    ${small} < ${full}

*** Keywords ***
Open Browser For Recording
    New Browser    ${BROWSER}    headless=${DEMO_HEADLESS}
    Set Presenter Mode    True

Record Ticket Purchase
    [Arguments]    &{har}
    New Context    viewport={'width': 1280, 'height': 720}    recordHar=${har}
    New Page    ${TICKETS_URL}
    Click    id=buy-conference
    Get Text    id=order-status    contains    Order #
    Close Context
    ${bytes} =    Get File Size    ${har}[path]
    ${requests} =    Evaluate    len(json.loads(pathlib.Path($har['path']).read_text())['log']['entries'])
    ...    modules=json,pathlib
    Log    HAR ${har}[path]: ${{ round($bytes / 1024, 1) }} KB, ${requests} requests
    RETURN    ${bytes}
