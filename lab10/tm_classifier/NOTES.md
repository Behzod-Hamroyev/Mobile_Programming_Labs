# Lab 10 notes - Teach It, Ship It

## Part 1 - Train and export the model

**Classes.** Six, exactly as they appear in `labels.txt`:

| # | Class | What it is |
| --- | --- | --- |
| 0 | Mug | a green printed mug |
| 1 | Bottle | a blue bottle |
| 2 | Keys | a bunch of keys with a car remote |
| 3 | Pen | a silver pen |
| 4 | Power Bank | a black power bank with a strap |
| 5 | Nothing | the empty background, no object |

**What does the model answer when it sees an object that belongs to none of your classes? How does the background class change that?**

It always answers, and it always answers with one of the classes it knows. The last layer is a softmax over exactly the classes it was trained on, so the numbers are forced to add up to 1: shown a shoe, the model does not have an "I do not know" output, it spreads the probability over the six labels and the nearest-looking one wins, often with a high percentage. A background class ("Nothing", an empty desk) gives that probability somewhere sensible to go, so an unknown object on the desk tends to land on the background class rather than stealing a confident score from Mug. It narrows the problem but does not solve it: the model still cannot say "this is something new", it can only say "this looks most like the class I call Nothing".

**Floating point versus Quantized: size, input type, and what the Dart code would have to do.**

The floating point file keeps the weights as 32-bit floats; the quantized file stores them as 8-bit integers, so it is roughly four times smaller and usually faster on a phone, at the cost of a little accuracy. The input type changes with it: the float model wants a `[1, 224, 224, 3]` tensor of floats normalised to -1..1, which is why the code divides by 127.5 and subtracts 1, while the quantized model wants raw `uint8` values 0..255 with no normalisation at all. The output changes the same way - float probabilities that already add up to 1, versus `uint8` scores that have to be divided by 255 before they mean anything. So supporting both means branching on the tensor type in `classify`, not just swapping the file.
