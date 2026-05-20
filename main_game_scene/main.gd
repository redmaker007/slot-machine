extends Node

@export var output_label: Label

enum Symbol {
	CHERRY, LEMON, ORANGE, PLUM, BELL, DIAMOND, SEVEN, COOKIE, COIN, CASH
}

const SYMBOL_DISPLAY = {
	Symbol.CHERRY:  "🍒",
	Symbol.LEMON:   "🍋",
	Symbol.ORANGE:  "🍊",
	Symbol.PLUM:    "🍇",
	Symbol.BELL:    "🔔",
	Symbol.DIAMOND: "💎",
	Symbol.SEVEN:   "7",
	Symbol.COOKIE:  "🍪",
	Symbol.COIN:    "🪙",
	Symbol.CASH:    "💵",
}

const WEIGHTS = {
	Symbol.CHERRY:  28,
	Symbol.LEMON:   22,
	Symbol.ORANGE:  18,
	Symbol.PLUM:    12,
	Symbol.BELL:    8,
	Symbol.COOKIE:  5,
	Symbol.COIN:    3,
	Symbol.CASH:    3,
	Symbol.DIAMOND: 2,
	Symbol.SEVEN:   1,
}

const PAIR_MULT = {
	Symbol.CHERRY:  2.0,
	Symbol.LEMON:   2.0,
	Symbol.ORANGE:  2.0,
	Symbol.PLUM:    2.0,
	Symbol.BELL:    2.0,
	Symbol.COOKIE:  4.0,
	Symbol.COIN:    7.0,
	Symbol.CASH:    7.0,
	Symbol.DIAMOND: 10.0,
	Symbol.SEVEN:   20.0,
}

enum GameState { IDLE, RESULT }

var balance: int = 100
var bet: int = 0
var game_state: GameState = GameState.IDLE
var reel_count: int = 3
var last_reels: Array = []
var status_text: String = "请下注"

func _ready() -> void:
	update_display()

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed):
		return
	match event.keycode:
		KEY_A:
			if game_state == GameState.IDLE:
				put_money()
		KEY_R:
			if game_state == GameState.IDLE:
				reset_bet()
		KEY_SPACE:
			if game_state == GameState.IDLE:
				spin()

func put_money() -> void:
	bet += 10
	if bet > balance:
		status_text = "余额不足！"
		bet = 0
		update_display()
		return
	status_text = "下注中，下注金额：" + str(bet) + "$"
	update_display()

func reset_bet() -> void:
	bet = 0
	status_text = "请下注"
	update_display()

func spin() -> void:
	if bet <= 0:
		status_text = "请下注"
		update_display()
		return
	if bet > balance:
		status_text = "余额不足！"
		update_display()
		return

	balance -= bet
	last_reels = []
	for i in reel_count:
		last_reels.append(random_symbol())

	var winnings = check_win(last_reels)
	if winnings > 0:
		balance += winnings
		var mult = winnings / float(bet)
		status_text = "中了！倍率x" + str(snappedf(mult, 0.01)) + "！获得" + str(winnings) + "$"
	else:
		status_text = "可惜没中"
	bet = 0
	game_state = GameState.RESULT
	update_display()
	game_state = GameState.IDLE

func check_win(reels: Array) -> int:
	var counts = {}
	for s in reels:
		counts[s] = counts.get(s, 0) + 1

	var best = 0
	for symbol in counts:
		var count = counts[symbol]
		if count >= 2:
			var mult = (count - 1) * PAIR_MULT[symbol]
			var payout = roundi(bet * mult)
			if payout > best:
				best = payout
	return best

func random_symbol() -> Symbol:
	var total = 0
	for w in WEIGHTS.values():
		total += w
	var roll = randi() % total
	var cumulative = 0
	for symbol in WEIGHTS:
		cumulative += WEIGHTS[symbol]
		if roll < cumulative:
			return symbol
	return Symbol.CHERRY

func update_display() -> void:
	var sep = "-".repeat(10)
	var reel_str = ""
	if last_reels.is_empty():
		for i in reel_count:
			reel_str += "| ? "
		reel_str += "|"
	else:
		for s in last_reels:
			reel_str += "| " + SYMBOL_DISPLAY[s] + " "
		reel_str += "|"

	var text = ""
	text += sep + "\n"
	text += "玩家现有金额：" + str(balance) + "$\n"
	text += sep + "\n"
	text += reel_str + "\n"
	text += sep + "\n"
	text += "状态：" + status_text + "\n"
	text += sep + "\n"
	text += "A键下注10$ | R键重置下注 | 空格键开spin"

	output_label.text = text
