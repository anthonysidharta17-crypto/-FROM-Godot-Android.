extends Node
const PORT = 24680
func host() -> Error:
	var peer = ENetMultiplayerPeer.new()
	var result = peer.create_server(PORT, 1)
	if result == OK:
		multiplayer.multiplayer_peer = peer
	return result
func join(address: String) -> Error:
	var peer = ENetMultiplayerPeer.new()
	var result = peer.create_client(address, PORT)
	if result == OK:
		multiplayer.multiplayer_peer = peer
	return result
func leave():
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
