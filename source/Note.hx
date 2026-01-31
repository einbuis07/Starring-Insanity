package;

import flixel.FlxSprite;
import flixel.util.FlxColor;

class Note extends FlxSprite {
    public var strumTime:Float = 0;
    public var column:Int = 0;

    public function new(time:Float, col:Int) {
        // Spawn them at 0,0—we'll handle the "ghost" by making them 
        // start way off-bottom in the update math
        super(0, 0); 
        strumTime = time;
        column = col;
        makeGraphic(50, 50, FlxColor.WHITE);
    }

    override function update(elapsed:Float) {
        super.update(elapsed);

        var laneX:Float = 200 + (column * 100);
        var wave:Float = Math.sin(Conductor.songPosition / 150) * 50;
        x = laneX + wave;

        // Use the variable from OptionsState here!
        // Lowering the base multiplier (e.g., from 2.5 to 0.7) 
        // will make '1.0' speed feel much more natural.
        y = 50 + (strumTime - Conductor.songPosition) * (OptionsState.scrollSpeed * 0.7); 
    }
}