*** Settings ***
Library             Browser
Library             Dialogs
Resource            ../variables.resource

Suite Setup         Open Ticket Shop
Suite Teardown      Close Browser    ALL

*** Variables ***
${TICKETS_URL} =    ${ROOT_URL}robocon-tickets.html
${DEMO_PAUSE} =     ${True}
${DEMO_HEADLESS} =    ${False}

*** Test Cases ***
Buy A Ticket
    Go To    ${TICKETS_URL}
    Click    id=buy-conference
    Get Text    id=order-status    contains    Order #
    Demo Pause    Next: Abort Requests makes every payment request fail.

Buy A Ticket When The Payment Service Is Down
    Go To    ${TICKETS_URL}
    ${rule} =    Abort Requests    **/api/tickets/order
    VAR    ${PAYMENT_OUTAGE} =    ${rule}    scope=SUITE
    Click    id=buy-conference
    Get Text    id=order-status    ==    Payment failed. Please try again.
    Demo Pause    The browser never reached the server: Abort Requests failed the request.

See The Tickets When Everything Is Sold Out
    [Teardown]    Remove All Route Rules
    Demo Pause    Next: Mock Responses answers instead of the server: everything is sold out.
    Mock Responses    **/api/tickets    path=${CURDIR}/sold_out_tickets.json
    Go To    ${TICKETS_URL}
    Get Element Count    css=.ticket.sold-out    ==    3
    Get Element States    id=buy-conference    contains    disabled
    Demo Pause    The whole answer was mocked, the server was never asked.

See The Tickets When The Conference Is Sold Out
    [Teardown]    Remove All Route Rules
    Demo Pause    Next: Modify Responses changes one field of the real server answer.
    Modify Responses    **/api/tickets    json_patch={"tickets": {"conference": {"seatsLeft": 0}}}
    Go To    ${TICKETS_URL}
    Get Text    id=ticket-conference    contains    SOLD OUT
    Get Text    id=ticket-workshops    contains    12 seats left
    Demo Pause    Only the conference is sold out, the rest is the real server answer.

*** Keywords ***
Open Ticket Shop
    New Browser    ${BROWSER}    headless=${DEMO_HEADLESS}
    New Context    viewport={'width': 1280, 'height': 720}
    New Page
    Set Presenter Mode    True

Demo Pause
    [Arguments]    ${caption}
    IF    ${DEMO_PAUSE}    Pause Execution    ${caption}
