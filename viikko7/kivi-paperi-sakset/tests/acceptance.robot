*** Settings ***
Library           Browser
Library           Process
Library           RequestsLibrary
Suite Setup       Start Web App
Suite Teardown    Stop Web App

*** Variables ***
${PROJECT_ROOT}    ${CURDIR}${/}..
${SRC_DIR}         ${PROJECT_ROOT}${/}src
${BASE_URL}        http://127.0.0.1:5000

*** Test Cases ***
Home Page And Static Assets Are Served
    ${response}=    GET    ${BASE_URL}/    expected_status=200
    Should Contain    ${response.text}    Kivi, paperi, sakset
    Should Contain    ${response.text}    Oppiva tekoäly
    GET    ${BASE_URL}/static/game.js    expected_status=200
    GET    ${BASE_URL}/static/styles.css    expected_status=200

Player Can Play Against The Basic AI
    ${game-id}=    Start Game    b
    &{payload}=    Create Dictionary    move=k
    ${response}=    POST    ${BASE_URL}/api/games/${game-id}/rounds    json=${payload}    expected_status=200
    ${round}=    Call Method    ${response}    json
    Should Be Equal    ${round}[move]    k
    Should Contain    k p s    ${round}[opponent_move]
    Should Be Equal As Integers    ${round}[score][player]    0
    Should Be Equal As Integers    ${round}[score][opponent]    1

Two Players Can Play A Round
    ${game-id}=    Start Game    a
    &{payload}=    Create Dictionary    move=k    opponent_move=s
    ${response}=    POST    ${BASE_URL}/api/games/${game-id}/rounds    json=${payload}    expected_status=200
    ${round}=    Call Method    ${response}    json
    Should Be Equal    ${round}[result]    player
    Should Be Equal As Integers    ${round}[score][player]    1

Player Can Play Against The Learning AI
    ${game-id}=    Start Game    c
    &{payload}=    Create Dictionary    move=p
    ${response}=    POST    ${BASE_URL}/api/games/${game-id}/rounds    json=${payload}    expected_status=200
    ${round}=    Call Method    ${response}    json
    Should Contain    k p s    ${round}[opponent_move]
    Should Contain    player opponent tie    ${round}[result]

Invalid Game Mode Is Rejected
    &{payload}=    Create Dictionary    mode=invalid
    ${response}=    POST    ${BASE_URL}/api/games    json=${payload}    expected_status=400
    ${body}=    Call Method    ${response}    json
    Should Be Equal    ${body}[error]    Tuntematon pelimuoto

Invalid Move Is Rejected
    ${game-id}=    Start Game    b
    &{payload}=    Create Dictionary    move=x
    POST    ${BASE_URL}/api/games/${game-id}/rounds    json=${payload}    expected_status=400

Match Ends When Either Player Reaches Five Wins
    ${player-game}=    Start Game    a
    FOR    ${index}    IN RANGE    5
        ${round}=    Play Round    ${player-game}    k    s
    END
    Should Be Equal    ${round}[finished]    ${True}
    Should Be Equal    ${round}[winner]    player
    Should Be Equal As Integers    ${round}[score][player]    5
    &{payload}=    Create Dictionary    move=k    opponent_move=s
    POST    ${BASE_URL}/api/games/${player-game}/rounds    json=${payload}    expected_status=409

    ${opponent-game}=    Start Game    a
    FOR    ${index}    IN RANGE    5
        ${round}=    Play Round    ${opponent-game}    s    k
    END
    Should Be Equal    ${round}[finished]    ${True}
    Should Be Equal    ${round}[winner]    opponent
    Should Be Equal As Integers    ${round}[score][opponent]    5

Can Start And Play A New Game After Winning
    New Page    ${BASE_URL}
    Click    css=button[data-mode="a"]
    Click    css=[data-testid="start-game"]
    FOR    ${index}    IN RANGE    5
        Click    css=button[data-player="1"][data-move="k"]
        Click    css=button[data-player="2"][data-move="s"]
    END
    Wait Until Keyword Succeeds    5s    100ms    Score Should Be    css=[data-testid="player-score"]    5
    ${status}=    Get Text    css=#game-status
    Should Contain    ${status}    PELI PÄÄTTYNYT
    Click    css=#new-game
    Click    css=button[data-mode="a"]
    Click    css=[data-testid="start-game"]
    Click    css=button[data-player="1"][data-move="k"]
    Click    css=button[data-player="2"][data-move="s"]
    Wait Until Keyword Succeeds    5s    100ms    Score Should Be    css=[data-testid="player-score"]    1
    Wait Until Keyword Succeeds    5s    100ms    Score Should Be    css=[data-testid="opponent-score"]    0
    ${result}=    Get Text    css=[data-testid="round-result"]
    Should Contain    ${result}    Voitit kierroksen!

*** Keywords ***
Start Web App
    ${python}=    Evaluate    sys.executable    modules=sys
    Start Process    ${python}    web_app.py    cwd=${SRC_DIR}    alias=webapp
    Wait Until Keyword Succeeds    20s    1s    Check Web App
    New Browser    chromium    headless=${True}
    New Context

Check Web App
    GET    ${BASE_URL}/api/health    expected_status=200

Start Game
    [Arguments]    ${mode}
    &{payload}=    Create Dictionary    mode=${mode}
    ${response}=    POST    ${BASE_URL}/api/games    json=${payload}    expected_status=200
    ${game}=    Call Method    ${response}    json
    RETURN    ${game}[game_id]

Play Round
    [Arguments]    ${game-id}    ${move}    ${opponent-move}
    &{payload}=    Create Dictionary    move=${move}    opponent_move=${opponent-move}
    ${response}=    POST    ${BASE_URL}/api/games/${game-id}/rounds    json=${payload}    expected_status=200
    ${round}=    Call Method    ${response}    json
    RETURN    ${round}

Score Should Be
    [Arguments]    ${selector}    ${expected}
    ${score}=    Get Text    ${selector}
    Should Be Equal    ${score}    ${expected}

Stop Web App
    Close Browser
    Terminate Process    webapp    kill=${True}
