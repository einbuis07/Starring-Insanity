package;

import flixel.FlxG;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.math.FlxMath;

class PlayState extends FlxState 
{
    // Variables
    var notes:FlxTypedGroup<Note>;
    var strumLine:FlxTypedGroup<StrumNote>;
    var keys:Array<String> = ["D", "F", "J", "K"];

    var nextNoteTime:Float = 0;
    var combo:Int = 0;
    var misses:Int = 0;

    var comboText:FlxText;
    var missText:FlxText;
    var countdownText:FlxText;
    var timeTxt:FlxText;

    var countdownTimer:Float = 3; 
    var isStarting:Bool = true;
	

    override public function create():Void {
        super.create();

        // RESET EVERYTHING
        combo = 0;
        misses = 0;
        nextNoteTime = 0; 
        Conductor.songPosition = -3000; // Match 3s countdown
        Conductor.mapBPM(180);

        strumLine = new FlxTypedGroup<StrumNote>();
        add(strumLine);
        for (i in 0...4) {
            strumLine.add(new StrumNote(i));
        }
        
        notes = new FlxTypedGroup<Note>();
        add(notes);

        // UI SETUP
        comboText = new FlxText(0, FlxG.height - 80, FlxG.width, "COMBO: 0", 32).setFormat(null, 32, FlxColor.YELLOW, CENTER);
        comboText.setBorderStyle(OUTLINE, FlxColor.BLACK, 2);
        add(comboText);

        missText = new FlxText(0, FlxG.height - 40, FlxG.width, "MISSES: 0", 24).setFormat(null, 24, FlxColor.RED, CENTER);
        missText.setBorderStyle(OUTLINE, FlxColor.BLACK, 1.5);
        add(missText);

        countdownText = new FlxText(0, 0, FlxG.width, "3", 64).setFormat(null, 64, FlxColor.WHITE, CENTER);
        countdownText.screenCenter();
        add(countdownText);

        timeTxt = new FlxText(0, 20, FlxG.width, "0:00", 24).setFormat(null, 24, FlxColor.WHITE, CENTER);
        timeTxt.setBorderStyle(OUTLINE, FlxColor.BLACK, 1.5);
        add(timeTxt);
    }

    override public function update(elapsed:Float):Void {
        super.update(elapsed);

        // --- 1. THE ONLY TIME-KEEPING LOGIC ---
        if (isStarting) {
            countdownTimer -= elapsed;
            Conductor.songPosition = -(countdownTimer * 1000); 

            if (countdownTimer >= 2) countdownText.text = "3";
            else if (countdownTimer >= 1) countdownText.text = "2";
            else if (countdownTimer >= 0) countdownText.text = "1";
            else {
                countdownText.text = "GO!";
                isStarting = false;
                flixel.tweens.FlxTween.tween(countdownText, {alpha: 0}, 0.5);
                if (FlxG.sound.music != null) FlxG.sound.music.play();
            }
        } else {
			// We multiply elapsed by our songRate! 
			// If rate is 2.0, time moves twice as fast.
			if (FlxG.sound.music != null && FlxG.sound.music.playing) {
				// Warning: Changing pitch of music requires extra Flixel setup, 
				// so for now, this works best for 'No Music' testing!
				Conductor.songPosition = FlxG.sound.music.time * OptionsState.songRate;
			} else {
				Conductor.songPosition += (elapsed * 1000) * OptionsState.songRate;
			}
		}

        // --- 2. UI UPDATES ---
        var totalSec:Int = Math.floor(Math.max(0, Conductor.songPosition) / 1000);
        timeTxt.text = Math.floor(totalSec / 60) + ":" + (totalSec % 60 < 10 ? "0" : "") + (totalSec % 60);

        // --- 3. INPUT & BOTPLAY ---
        handleInput();

        // --- 4. NOTE SPAWNING ---
		while (nextNoteTime < Conductor.songPosition + 1500) {
			if (OptionsState.spamMode) {
				// SPAM MODE: Spawn 4 notes at once every 20ms
				for (i in 0...4) {
					notes.add(new Note(nextNoteTime, i)); // One note per column
				}
				nextNoteTime += 20; 
			} else {
				// NORMAL MODE: Use your custom spacing
				notes.add(new Note(nextNoteTime, FlxG.random.int(0, 3)));
				nextNoteTime += OptionsState.noteSpacing; 
			}
		}
        // --- 5. MISS DETECTION ---
        notes.forEachAlive(function(note:Note) {
            if (note.y < -50) { 
                note.kill();
                misses++;
                missText.text = "MISSES: " + misses;
                combo = 0;
                comboText.text = "COMBO: 0";
                comboText.color = FlxColor.RED;
                FlxG.camera.shake(0.005, 0.1); 
            }
        });

        // --- 6. TEXT POLISH ---
        if (comboText.scale.x > 1) {
            var lerpVal:Float = FlxMath.bound(elapsed * 12, 0, 1);
            comboText.scale.x = FlxMath.lerp(comboText.scale.x, 1, lerpVal);
            comboText.scale.y = FlxMath.lerp(comboText.scale.y, 1, lerpVal);
        }
        if (comboText.color != FlxColor.WHITE) {
            comboText.color = FlxColor.interpolate(comboText.color, FlxColor.WHITE, elapsed * 5);
        }

        if (FlxG.keys.justPressed.ESCAPE) FlxG.switchState(new MainState());
    }

    function handleInput() {
        if (OptionsState.botplay) {
            notes.forEachAlive(function(note:Note) {
                if (note.strumTime <= Conductor.songPosition) {
                    strumLine.members[note.column].press();
                    checkHit(note.column);
                }
            });
        } else {
            for (i in 0...keys.length) {
                if (FlxG.keys.anyJustPressed([keys[i]])) {
                    strumLine.members[i].press(); 
                    checkHit(i);
                }
            }
        }
    }

    function checkHit(column:Int):Void {
        notes.forEachAlive(function(note:Note) {
            // Hit window of 60 pixels
            if (note.column == column && Math.abs(note.y - 50) < 60) {
                note.kill();
                combo++;
                comboText.text = "COMBO: " + combo;
                strumLine.members[column].color = FlxColor.WHITE;
                comboText.color = FlxColor.YELLOW;
                comboText.scale.set(1.4, 1.4);
            }
        });
    }
}