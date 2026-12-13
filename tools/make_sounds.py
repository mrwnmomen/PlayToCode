"""Render PlayToCode's original bubble and bell family with the standard library."""
from pathlib import Path
import math
import struct
import wave

ROOT = Path(__file__).resolve().parents[1]
RATE = 44100
# onset, pitch in Hz, decay, relative level
NOTES = {
    'correct': [(0, 659, .081, .85), (.091, 988, .122, 1)],
    'retry': [(0, 392, .063, .78), (.094, 330, .09, .68)],
    'streak': [(0, 494, .105, .8), (.074, 659, .10, .88),
               (.158, 831, .11, .86), (.266, 988, .162, .98), (.27, 494, .15, .58)],
    'complete': [(0, 330, .10, .9), (.09, 494, .1, .8),
                 (.18, 659, .13, .86), (.32, 831, .17, .87), (.32, 494, .16, .67)],
    'perfect': [(0, 415, .11, .76), (.075, 494, .12, .86),
                (.15, 659, .13, .85), (.23, 988, .14, .92),
                (.37, 1318, .16, .75), (.37, 659, .18, .8)]
}


def render(name):
    bubble = name in ('pop', 'tap')
    decay = .024 if name == 'tap' else .033
    notes = [(0, 820 if name == 'tap' else 705, decay, 1)] if bubble else NOTES[name]
    samples = [0.] * int(RATE * max(.125, max(start+5*d for start, _, d, _ in notes)))
    for start, hz, d, level in notes:
        for i in range(int(5*d*RATE)):
            t = i/RATE
            # Fast upward glide for a bubble, gentle detuning for the bells.
            bend = -.56 if bubble else .022
            glide = .023 if bubble else .016
            phase = math.tau*hz*(t + bend*glide*(1-math.exp(-t/glide)))
            tone = math.sin(phase) + .19*math.sin(2.004*phase)*math.exp(-32*t)
            if not bubble:
                tone += .09*math.sin(3.01*phase)*math.exp(-18*t)
            envelope = min(1, t/.003, (5*d-t)/.009)*math.exp(-t/d)
            samples[int(start*RATE)+i] += level*envelope*tone
    peak_db = {'pop': -34.46, 'tap': -25, 'retry': -22}.get(name, -18)
    gain = 32767*10**(peak_db/20)/max(map(abs,samples))
    return struct.pack('<%dh' % len(samples), *(round(x*gain) for x in samples))


def save(path, pcm):
    with wave.open(str(ROOT/path), 'wb') as output:
        output.setparams((1, 2, RATE, 0, 'NONE', ''))
        output.writeframes(pcm)


if __name__ == '__main__':
    preview = []
    for cue in ('pop','tap',*NOTES):
        data = render(cue)
        save('assets/sounds/'+cue+'.wav', data)
        preview.append(data)
    save('docs/sound-preview.wav',bytes(RATE//2).join(preview))
