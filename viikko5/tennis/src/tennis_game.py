class TennisGame:
    DECISIVE_SCORE_THRESHOLD = 4

    def __init__(self, player1_name, player2_name):
        self.player1_name = player1_name
        self.player2_name = player2_name
        self.player1_score = 0
        self.player2_score = 0

    def won_point(self, player_name):
        if player_name == "player1":
            self.player1_score = self.player1_score + 1
        else:
            self.player2_score = self.player2_score + 1

    def _get_score_equal(self):
        if self.player1_score == 0:
            return "Love-All"
        if self.player1_score == 1:
            return "Fifteen-All"
        if self.player1_score == 2:
            return "Thirty-All"
        return "Deuce"

    def _get_score_decisive(self):
        score_diff = self.player1_score - self.player2_score

        if score_diff == 1:
            return "Advantage player1"
        if score_diff == -1:
            return "Advantage player2"
        if score_diff >= 2:
            return "Win for player1"
        return "Win for player2"

    def get_score(self):
        score = ""

        # If equal we just print these and nothing else
        if self.player1_score == self.player2_score:
            score = self._get_score_equal()
        # If not equal, and we fulfill those conditions, we print the advantage or win for player
        elif (
            self.player1_score >= self.DECISIVE_SCORE_THRESHOLD
            or self.player2_score >= self.DECISIVE_SCORE_THRESHOLD
        ):
            score = self._get_score_decisive()
        # else we do this shit
        else:
            current_player_score = 0
            for player_number in range(1, 3):
                if player_number == 1:
                    current_player_score = self.player1_score
                else:
                    score = score + "-"
                    current_player_score = self.player2_score

                if current_player_score == 0:
                    score = score + "Love"
                elif current_player_score == 1:
                    score = score + "Fifteen"
                elif current_player_score == 2:
                    score = score + "Thirty"
                elif current_player_score == 3:
                    score = score + "Forty"

        return score
