@abstract class_name TileEntityState
extends Resource

var entity:TileEntity
var board_position:Vector2i
@abstract
func placed_on(tile: Tile)->void
@abstract
func on_kill(killed: TileEntity) -> void
@abstract
func on_tick(tileEnitity: TileEntity) -> void
