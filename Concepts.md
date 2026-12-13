# <Concept name>

## Concept notes

- A synchronous FIFO is a data buffer whose read and write operations both use the same clock
- pointers and flags update on the clock
- all data transfers between the FIFO and logic happen on clock edges
- FIFO holds extra words words; when there is an excess of words the container holds the extra words until there is space for them
  
###Depth and Width
- width: number of bits in each entry; sets how much data moces in one write or read
- Depth: number of entries the FIFO can hold; must hold the largest difference between the amount written and read

Depth = B - B x (R/W) 
      = B x (1 - R/W)
B: Amount of words (burst)
W: rate at which it is written
R: Rate at which it is read

## In plain words
<!-- 2–4 sentences. Explain it like you would to someone who knows basic digital logic. -->
### FIFO: First In First Out
Synchronous FIFO: like a container where the first thing that was put in is the first thing that is taken out. Everything gets taken out in the order that is put in. 

What makes it synchronous?
- the action to write and read something from the container uses the same clock

## Diagram
<!-- Your own diagram (draw.io, Excalidraw, or a waveform screenshot). -->

## Example
```systemverilog
// Small, focused code example
```

## Experiment
<!-- What I simulated to see it work, and to see it break. Include a waveform screenshot. -->

## Common interview questions
- Q:
  - A (in my words):

## Used in
- [project-name](link) — how it showed up there

## Sources
- 
