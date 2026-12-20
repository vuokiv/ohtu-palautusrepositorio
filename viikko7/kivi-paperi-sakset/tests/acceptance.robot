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

Set Ends Only After Three Points And A Two-Point Lead
    ${game-id}=    Start Game    a
    ${round}=    Play Round    ${game-id}    k    s
    ${round}=    Play Round    ${game-id}    s    k
    ${round}=    Play Round    ${game-id}    k    s
    ${round}=    Play Round    ${game-id}    s    k
    ${round}=    Play Round    ${game-id}    k    s
    Should Be Equal    ${round}[set_finished]    ${False}
    Should Be Equal As Integers    ${round}[score][player]    3
    Should Be Equal As Integers    ${round}[score][opponent]    2
    ${round}=    Play Round    ${game-id}    k    s
    Should Be Equal    ${round}[set_finished]    ${True}
    Should Be Equal As Integers    ${round}[sets][player]    1
    Should Be Equal As Integers    ${round}[score][player]    0

Match Ends After Three Sets With A Two-Set Lead
    ${player-game}=    Start Game    a
    ${round}=    Win Set    ${player-game}    player
    Should Be Equal    ${round}[set_finished]    ${True}
    Should Be Equal    ${round}[set_winner]    player
    Should Be Equal As Integers    ${round}[score][player]    0
    Should Be Equal As Integers    ${round}[sets][player]    1
    ${round}=    Win Set    ${player-game}    opponent
    ${round}=    Win Set    ${player-game}    player
    ${round}=    Win Set    ${player-game}    opponent
    Should Be Equal    ${round}[finished]    ${False}
    Should Be Equal As Integers    ${round}[sets][player]    2
    Should Be Equal As Integers    ${round}[sets][opponent]    2
    ${round}=    Win Set    ${player-game}    player
    ${round}=    Win Set    ${player-game}    player
    Should Be Equal    ${round}[finished]    ${True}
    Should Be Equal    ${round}[winner]    player
    Should Be Equal As Integers    ${round}[sets][player]    4
    Should Be Equal As Integers    ${round}[sets][opponent]    2

    ${opponent-game}=    Start Game    a
    ${round}=    Win Set    ${opponent-game}    opponent
    ${round}=    Win Set    ${opponent-game}    player
    ${round}=    Win Set    ${opponent-game}    opponent
    ${round}=    Win Set    ${opponent-game}    player
    Should Be Equal    ${round}[finished]    ${False}
    ${round}=    Win Set    ${opponent-game}    opponent
    ${round}=    Win Set    ${opponent-game}    opponent
    Should Be Equal    ${round}[finished]    ${True}
    Should Be Equal    ${round}[winner]    opponent
    Should Be Equal As Integers    ${round}[sets][player]    2
    Should Be Equal As Integers    ${round}[sets][opponent]    4

Completed Match Rejects Additional Rounds
    ${game-id}=    Start Game    a
    ${round}=    Win Set    ${game-id}    player
    ${round}=    Win Set    ${game-id}    player
    ${round}=    Win Set    ${game-id}    player
    Should Be Equal    ${round}[finished]    ${True}
    &{payload}=    Create Dictionary    move=k    opponent_move=s
    POST    ${BASE_URL}/api/games/${game-id}/rounds    json=${payload}    expected_status=409    timeout=5

Can Start And Play A New Game After Winning
    New Page    ${BASE_URL}
    Start Game In Browser    a
    Complete Multiplayer Match
    Wait For Elements State    css=[data-testid="play-again"]    visible
    Score Should Be    css=[data-testid="player-sets"]    3
    ${status}=    Get Text    css=#game-status
    Should Contain    ${status}    PELI PÄÄTTYNYT
    Click    css=#new-game
    Start Game In Browser    a
    Score Should Be    css=[data-testid="player-match-wins"]    1
    Score Should Be    css=[data-testid="player-score"]    0
    Click    css=button[data-player="1"][data-move="k"]
    Wait For Elements State    css=#second-player-panel    visible
    Wait For Elements State    css=button[data-player="2"][data-move="s"]    enabled
    Click    css=button[data-player="2"][data-move="s"]
    Wait Until Keyword Succeeds    5s    100ms    Score Should Be    css=[data-testid="player-score"]    1
    Wait Until Keyword Succeeds    5s    100ms    Score Should Be    css=[data-testid="opponent-score"]    0
    ${result}=    Get Text    css=[data-testid="round-result"]
    Should Contain    ${result}    Voitit kierroksen!

Can Replay A Completed Match And Keep Its Mode Tally
    New Page    ${BASE_URL}
    Start Game In Browser    a
    Complete Multiplayer Match
    Wait For Elements State    css=[data-testid="play-again"]    visible
    Score Should Be    css=[data-testid="player-match-wins"]    1
    Click    css=[data-testid="play-again"]
    Wait For Elements State    css=[data-testid="play-again"]    hidden
    Score Should Be    css=[data-testid="player-score"]    0
    Score Should Be    css=[data-testid="player-sets"]    0
    Score Should Be    css=[data-testid="player-match-wins"]    1
    Click    css=button[data-player="1"][data-move="k"]
    Wait For Elements State    css=#second-player-panel    visible
    Wait For Elements State    css=button[data-player="2"][data-move="s"]    enabled
    Click    css=button[data-player="2"][data-move="s"]
    Wait Until Keyword Succeeds    5s    100ms    Score Should Be    css=[data-testid="player-score"]    1

Set Tally Is Separate By Game Mode
    New Page    ${BASE_URL}
    Start Game In Browser    a
    Complete Multiplayer Match
    Score Should Be    css=[data-testid="player-match-wins"]    1
    Click    css=#new-game
    Start Game In Browser    b
    Score Should Be    css=[data-testid="player-match-wins"]    0
    Score Should Be    css=[data-testid="opponent-match-wins"]    0

Can Replay A Basic AI Match
    New Page    ${BASE_URL}
    Start Game In Browser    b
    Complete Basic AI Match
    Wait For Elements State    css=[data-testid="play-again"]    visible
    Score Should Be    css=[data-testid="player-match-wins"]    1
    Click    css=[data-testid="play-again"]
    Wait For Elements State    css=[data-testid="play-again"]    hidden
    Score Should Be    css=[data-testid="player-match-wins"]    1
    Score Should Be    css=[data-testid="player-sets"]    0

Can Replay A Learning AI Match
    New Page    ${BASE_URL}
    Start Game In Browser    c
    Complete Learning AI Opponent Match
    Wait For Elements State    css=[data-testid="play-again"]    visible
    Score Should Be    css=[data-testid="opponent-match-wins"]    1
    Click    css=[data-testid="play-again"]
    Wait For Elements State    css=[data-testid="play-again"]    hidden
    Score Should Be    css=[data-testid="opponent-match-wins"]    1
    Score Should Be    css=[data-testid="opponent-sets"]    0

*** Keywords ***
Start Web App
    ${python}=    Evaluate    sys.executable    modules=sys
    Start Process    ${python}    web_app.py    cwd=${SRC_DIR}    alias=webapp    stdout=${OUTPUT DIR}${/}webapp.log    stderr=STDOUT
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
    ${response}=    POST    ${BASE_URL}/api/games/${game-id}/rounds    json=${payload}    expected_status=200    timeout=5
    ${round}=    Call Method    ${response}    json
    RETURN    ${round}

Start Game In Browser
    [Arguments]    ${mode}
    Click    css=button[data-mode="${mode}"]
    Click    css=[data-testid="start-game"]
    Wait For Elements State    css=[data-testid="game-panel"]    visible
    Wait For Elements State    css=[data-testid="play-again"]    hidden

Win Set
    [Arguments]    ${game-id}    ${winner}
    IF    '${winner}' == 'player'
        ${move}=    Set Variable    k
        ${opponent-move}=    Set Variable    s
    ELSE
        ${move}=    Set Variable    s
        ${opponent-move}=    Set Variable    k
    END
    FOR    ${index}    IN RANGE    3
        ${round}=    Play Round    ${game-id}    ${move}    ${opponent-move}
    END
    RETURN    ${round}

Complete Multiplayer Match
    FOR    ${set-index}    IN RANGE    3
        FOR    ${round-index}    IN RANGE    3
            Click    css=button[data-player="1"][data-move="k"]
            Wait For Elements State    css=#second-player-panel    visible
            Wait For Elements State    css=button[data-player="2"][data-move="s"]    enabled
            Click    css=button[data-player="2"][data-move="s"]
            Wait For Elements State    css=#second-player-panel    hidden
        END
    END

Complete Basic AI Match
    @{moves}=    Create List    s    k    p    s    k    p    s    k    p
    FOR    ${index}    ${move}    IN ENUMERATE    @{moves}
        Click    css=button[data-player="1"][data-move="${move}"]
        Wait For Round To Finish
        IF    ${index} == 8
            Wait For Elements State    css=[data-testid="play-again"]    visible
        ELSE
            Wait For Elements State    css=button[data-player="1"][data-move="${move}"]    enabled
        END
    END

Complete Learning AI Opponent Match
    FOR    ${index}    IN RANGE    20
        Click    css=button[data-player="1"][data-move="s"]
        Wait For Round To Finish
        ${sets}=    Get Text    css=[data-testid="opponent-sets"]
        IF    '${sets}' == '3'
            Wait For Elements State    css=[data-testid="play-again"]    visible
            Exit For Loop
        END
        Wait For Elements State    css=button[data-player="1"][data-move="s"]    enabled
    END
    Score Should Be    css=[data-testid="opponent-sets"]    3

Wait For Round To Finish
    Wait Until Keyword Succeeds    5s    100ms    Round Result Is Updated

Round Result Is Updated
    ${result}=    Get Text    css=[data-testid="round-result"]
    Should Not Be Equal    ${result}    Kierrosta pelataan…

Score Should Be
    [Arguments]    ${selector}    ${expected}
    ${score}=    Get Text    ${selector}
    Should Be Equal    ${score}    ${expected}

Stop Web App
    Close Browser
    Terminate Process    webapp    kill=${True}
