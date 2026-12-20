const moveNames = { k: "kivi", p: "paperi", s: "sakset" };
const resultMessages = {
  player: "Voitit kierroksen!",
  opponent: "Vastustaja voitti kierroksen.",
  tie: "Tasapeli!",
};

let selectedMode = null;
let gameId = null;
let firstMove = null;
let gameFinished = false;
const matchesByMode = {
  a: { player: 0, opponent: 0 },
  b: { player: 0, opponent: 0 },
  c: { player: 0, opponent: 0 },
};

const setupPanel = document.querySelector("#setup-panel");
const gamePanel = document.querySelector("#game-panel");
const startButton = document.querySelector("#start-game");
const setupError = document.querySelector("#setup-error");
const secondPlayerPanel = document.querySelector("#second-player-panel");
const roundResult = document.querySelector("#round-result");
const gameStatus = document.querySelector("#game-status");
const playAgainButton = document.querySelector("#play-again");

document.querySelectorAll("[data-mode]").forEach((button) => {
  button.addEventListener("click", () => {
    selectedMode = button.dataset.mode;
    document.querySelectorAll("[data-mode]").forEach((choice) => {
      choice.classList.toggle("selected", choice === button);
      choice.setAttribute("aria-pressed", String(choice === button));
    });
    startButton.disabled = false;
    setupError.hidden = true;
  });
});

startButton.addEventListener("click", startGame);
playAgainButton.addEventListener("click", startGame);
document.querySelector("#new-game").addEventListener("click", showSetup);

document.querySelectorAll("[data-player='1']").forEach((button) => {
  button.addEventListener("click", () => chooseMove(button.dataset.move));
});

document.querySelectorAll("[data-player='2']").forEach((button) => {
  button.addEventListener("click", () => playRound(firstMove, button.dataset.move));
});

async function startGame() {
  const replaying = !gamePanel.hidden;
  startButton.disabled = true;
  playAgainButton.disabled = true;
  setupError.hidden = true;

  try {
    const response = await fetch("/api/games", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ mode: selectedMode }),
    });
    const data = await response.json();
    if (!response.ok) {
      throw new Error(data.error || "Pelin aloittaminen epäonnistui.");
    }

    gameId = data.game_id;
    gameFinished = false;
    setMoveButtonsDisabled(false);
    playAgainButton.hidden = true;
    setupPanel.hidden = true;
    gamePanel.hidden = false;
    gameStatus.textContent = "02 / PELI KÄYNNISSÄ";
    secondPlayerPanel.hidden = true;
    document.querySelector("#opponent-name").textContent = {
      a: "Kaksinpeli",
      b: "Tekoäly",
      c: "Oppiva tekoäly",
    }[selectedMode];
    setScore({ player: 0, opponent: 0, ties: 0 });
    setSetScore({ player: 0, opponent: 0 });
    updateMatchTally();
    roundResult.textContent = "Ensimmäinen kierros — oletko valmis?";
    document.querySelector("#move-prompt").textContent =
      selectedMode === "a" ? "Ensimmäisen pelaajan siirto" : "Valitse siirtosi";
  } catch (error) {
    if (replaying) {
      roundResult.textContent = error.message;
    } else {
      setupError.textContent = error.message;
      setupError.hidden = false;
      startButton.disabled = false;
    }
  } finally {
    playAgainButton.disabled = false;
  }
}

function chooseMove(move) {
  firstMove = move;
  if (selectedMode === "a") {
    document.querySelector("#move-prompt").textContent =
      `Ensimmäinen pelaaja valitsi ${moveNames[move]}. Toisen pelaajan vuoro.`;
    secondPlayerPanel.hidden = false;
    return;
  }
  playRound(move);
}

async function playRound(move, opponentMove = null) {
  setMoveButtonsDisabled(true);
  roundResult.textContent = "Kierrosta pelataan…";

  try {
    const body = { move };
    if (opponentMove) {
      body.opponent_move = opponentMove;
    }

    const response = await fetch(`/api/games/${gameId}/rounds`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body),
    });
    const data = await response.json();
    if (!response.ok) {
      throw new Error(data.error || "Kierroksen pelaaminen epäonnistui.");
    }

    setScore(data.score);
    setSetScore(data.sets);
    const opponentName = selectedMode === "a" ? "Toinen pelaaja" : "Tekoäly";
    roundResult.textContent =
      `${resultMessages[data.result]} ${moveNames[data.move]} – ${opponentName} valitsi ${moveNames[data.opponent_move]}.`;
    if (data.set_finished) {
      const setEnding = data.set_winner === "player"
        ? "Voitit erän!"
        : "Vastustaja voitti erän.";
      roundResult.textContent += ` ${setEnding}`;
    }
    if (data.finished) {
      gameFinished = true;
      gameStatus.textContent = "03 / PELI PÄÄTTYNYT";
      matchesByMode[selectedMode][data.winner] += 1;
      updateMatchTally();
      const ending = data.winner === "player"
        ? "Voitit ottelun!"
        : "Vastustaja voitti ottelun.";
      roundResult.textContent += ` ${ending}`;
      document.querySelector("#move-prompt").textContent = "Ottelu päättyi — voit pelata saman pelimuodon uudelleen.";
    } else {
      document.querySelector("#move-prompt").textContent =
        data.set_finished
          ? selectedMode === "a"
            ? "Uusi erä — ensimmäisen pelaajan siirto"
            : "Uusi erä — valitse siirtosi"
          : selectedMode === "a" ? "Ensimmäisen pelaajan siirto" : "Valitse siirtosi";
    }
  } catch (error) {
    roundResult.textContent = error.message;
  } finally {
    firstMove = null;
    secondPlayerPanel.hidden = true;
    setMoveButtonsDisabled(gameFinished);
    playAgainButton.hidden = !gameFinished;
  }
}

function setScore(score) {
  document.querySelector("#player-score").textContent = score.player;
  document.querySelector("#opponent-score").textContent = score.opponent;
  document.querySelector("#tie-score").textContent = score.ties;
}

function setSetScore(sets) {
  document.querySelector("#player-sets").textContent = sets.player;
  document.querySelector("#opponent-sets").textContent = sets.opponent;
}

function updateMatchTally() {
  const tally = matchesByMode[selectedMode];
  document.querySelector("#player-match-wins").textContent = tally.player;
  document.querySelector("#opponent-match-wins").textContent = tally.opponent;
}

function setMoveButtonsDisabled(disabled) {
  document.querySelectorAll(".move-button").forEach((button) => {
    button.disabled = disabled;
  });
}

function showSetup() {
  gamePanel.hidden = true;
  setupPanel.hidden = false;
  selectedMode = null;
  gameId = null;
  firstMove = null;
  gameFinished = false;
  startButton.disabled = true;
  document.querySelectorAll("[data-mode]").forEach((button) => {
    button.classList.remove("selected");
    button.setAttribute("aria-pressed", "false");
  });
}
