# Tinytris

## It's tetris... but tiny!

I was dared in college to write tetris in assembly. 

I forgot to do it until now.

It's already been done by projects like TetrOS. 
But I couldn't find any that had a full feature set.
I thought it would be a fun challenge to make a featureful
version with a smaller footprint.

This is the best I could do!

![Tinytris Screenshot](tinytris-screenshot.png)

It has a score, next-piece preview, double-buffering (so no screen flicker), restarting, and more.

Move left and right with the arrow keys, up arrow is rotate, 
down arrow is "move down fast" and space just floors 
the piece to its resting place.

I am sure there are ways of making it even smaller but
after a couple days I decided it was good enough. By the end
it felt like I was doing tetris with the binary itself.

I think there are a couple long jumps that could be short
jumps, and I don't think I did a great job managing the
registers as well as I could have.

For now, **I think this is the smallest tetris that exists**,
which is pretty cool. Enjoy -- and if you can beat the byte footprint
with similar or more features, email me @ jackson@thissell.me with
a nasty, evil email and parade your accomplishment around town.
I would be happy with that.

---

AI Statement: I asked Claude a couple questions about some
string instructions like `repne scasw` which I'm less familiar
with. It was just easier to me than scouring the x86 instruction
tables. **No code was written by AI.**
