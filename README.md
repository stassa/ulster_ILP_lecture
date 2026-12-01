A Hands-on Introduction to Inductive Logic Programming
======================================================

This is the repository for the lecture on Inductive Logic Programming (ILP)
presented at Ulster in 03 December 2026.

Repository directory structure
------------------------------

```
<installation root>
|
│   .gitignore                          : git ignore file
│   configuration.pl                    : Project configuration file used to load data
│   load_project.pl                     : Project load file.
│   README.md                           : This file
│
├───data                                : Data used in live coding session.
│       ackermann.pl                    : Ackermann function example.
│       encapsulated_path.pl            : Live coding data in encapsulated form.
│       list_last.pl                    : List last element example.
│       path.dot                        : Dot file for graph in path.pl.
│       path.pl                         : Live coding data.
│
├───lib                                 : Libraries used in live coding session.   
│   ├───encapsulation                   : Encapsulation library 
│   │       encapsulation.pl            : Encapsulate second- and first-order literals
│   │
│   └───lifting                         : Variabilisation library.
│           lifting.pl                  : Replace ground terms with variables
│           lifting_configuration.pl    : Config options for lifting.pl
│
├───output                              : Output directory for images etc.
│       path.jpeg                       : Rendering of dot file for graph in path.pl
│
├───slides                              : Lecture slides
│       ILP in the Age of LLMs.pdf      : Lecture slides pdf
│       ILP in the Age of LLMs.pptx     : Lecture slides Power Point
│
└───src                                 : Code for the live coding session
        vanilline.pl                    : Simplifed Meta-Interpretive Learning engine.

```

Table of Contents
-----------------

- [Lecture Slides](#lecture-slides)
- [Live Coding Session](#live-coding-session)
- [Vanilla](#vanilla)
- [Demo Session](#demo-session)
- [Bibliography](#bibliography)

Lecture Slides
--------------

You can find the slides for the lecture in the folder `slides`. The folder
includes a Power Point presentation and a pdf version of the same presentation.

Live Coding Session
-------------------

In this part of the lecture we will hand-code a prototype Meta-Interpretive
Learning (MIL) system. We will call this system Vanilline, because it's based
on a "vanilla" Prolog meta-interpreter.

The source code for the live coding session is in src/vanilline.pl and the data
we will use to train and test it is in data/path.pl.

If you want to follow along with the live coding session you will need to
install SWI-Prolog on your system. You can can download SWI-Prolog from the
following URL:

[SWI-Prolog downloads](https://www.swi-prolog.org/download/stable)

For the live coding session it's probably best to download and install the
latest [Stable Release](https://www.swi-prolog.org/download/stable)

There won't be time in the live coding session to do this, so it's better to be
prepared and download it before the lecture.

Vanilla
-------

The Vanilline meta-interpreter we saw in the live coding session is quite
limited and a bit clunky with its reliance on "lifting" to get rid of
substitutions of first-order variables.

A considerably more advanced version, called Vanilla, is available here:

[Vanilla](https://github.com/stassa/vanilla)

Vanilla started out as a module in Louise, one of the two MIL systems we will
see in the demo session. At some point it was split off into a standalone
learning and reasoning engine and placed in its own repository, above. That is
so it can be used to build new MIL systems, unrelated to Louise.

Vanilla comes with four MIL systems included as libraries. They are as follows:

1. [Simpleton](https://github.com/stassa/vanilla/tree/master/lib/simpleton)

As the name implies this is a very simple MIL system, an obligate one-shot
learner, meant as a basic example to demonstrate the development of MIL systems
with Vanilla.

2. [Metagol](https://github.com/stassa/vanilla/tree/master/lib/metagol)

This is a version of the original MIL system, Metagol. It is included to
demonstrate the ability of Vanilla to be used as a learning engine for existing
MIL systems.

3. [Louise](https://github.com/stassa/vanilla/tree/master/lib/louise) 

This is a shorter and less feature-full implementation of Louise than the
original one we will see in the examples. It is meant as a more advanced example
to illustrate the development of a more advanced MIL system on top of Vanilla.

4. [Poker](https://github.com/stassa/vanilla/tree/master/lib/poker)

This is a fully-fledged MIL system not really meant as a demonstration. We will
see more about Poker in the demo session.

Demo Session
------------

In this part of the lecture we will see examples of use of two real-world ILP
systems, Louise and Poker, both of the MIL persuasion.

If you want to follow along with the demo session on your computer, you will
need to clone the following repositories:

For the Louise even-odd example:

[louise](https://github.com/stassa/louise)

For the Louise maze-solving experiment:

[ijclr_2024_experiments](https://github.com/stassa/ijclr_2024_experiments)

For the Poker experiments:

[aaai_26_experiments](https://github.com/stassa/aaai_26_experiments)

For example, you can clone the Louise repository over ssh like this:

```
git clone git@github.com:stassa/louise.git
```

And so on for the other two.

## Louise

Louise is a MIL system based on the Top Program Construction algorithm (TPC).
The paper that introduced Louise can be found in the following URL and is
open-access:

[Top program construction and reduction for polynomial time Meta-Interpretive learning](https://link.springer.com/article/10.1007/s10994-020-05945-w)

TPC eschews optimality and instead learns the most general logic program that
entails all the positive examples and none of the negative examples, with
respect to the background theory. The benefit of this is that TPC is
exponentially more time-efficient than MIL implementations that search for an
optimal program, like for example the original MIL system, Metagol. You can
find details of that surprising result in the paper linked above.

### Learning "even" by inventing "odd"

For this example we will use the Louise you can get from the main Louse
repository, here:

[louise](https://github.com/stassa/louise)

The example in the demo is the same as the motivational example in the lecture
slides. You can find the experiment file for it in Louise's examples folder,
here:

[even_odd.pl](https://github.com/stassa/louise/blob/master/data/examples/even_odd.pl)

Take the following steps to run this example:

1. Startup Louise

If you want to have the IDE and documentation browser as we see in the demo,
start SWI-Prolog and point it to the `load_project.pl` file in the root
directory of your Louise installation:

```
% cd to Louise installation root
> swipl
Welcome to SWI-Prolog (threaded, 64 bits, version 10.1.19-37-g7adaebe9b)
SWI-Prolog comes with ABSOLUTELY NO WARRANTY. This is free software.
Please run ?- license. for legal details.

For online help and background, visit https://www.swi-prolog.org
For built-in help, use ?- help(Topic). or ?- apropos(Word).

?- [load_project].
% Started server at http://localhost:60824/pldoc/
Global stack limit 2,147,483,648
Table space 2,147,483,648
true.
```

Alterantively, if you're on windows, you can double-click `load_project.pl`.
It's a good idea to avoid that on a system where the $Editor variale is not set
to PCEmacs.

If you don't want the IDE and doc browser, you can instead start the project
by loading the `load_headless.pl` file, also in the root directory of your
Louise installation.

2. Select the odd-even experiment file

Edit the main configuration file in the root directory of your Louise
installation:

```
<louise>/configuration.pl
```

If you started Louise from `load_project.pl` this file will already be open in
the SWI-Prolog IDE.

Go to line 389 in that file and comment-out this line (remember that the Prolog
comment character is `%`):

```
experiment_file('data/examples/hello_world.pl',hello_world).
```

Then uncomment line 407:

```
%experiment_file('data/examples/even_odd.pl',even_odd).
```

3. Restart Louise.

Just to be sure, start a new Prolog session and start up Louise as you did
before.

If you started Louise from `load_project.pl`, the experiment file for `even_odd`
should now be open in the SWI-Prolog IDE.

4. Inspect the learning data:

```
?- list_mil_problem(even/1).
Positive examples
-----------------
even(4).

Negative examples
-----------------
:-even(3).

Background knowledge (First Order)
----------------------------------
zero/1:
zero(0).

prev/2:
prev(1,0).
prev(2,1).
prev(3,2).
prev(4,3).

Background knowledge(Second Order)
----------------------------------
(M1) ∃.P,Q ∀x: P(x)← Q(x)
(M2) ∃.P,Q,R ∀.x,y: P(x)← Q(x,y),R(y)

true
```

5. Make a learning query:

```
?- learn(even/1).
even(A):-zero(A).
'$1'(A):-prev(A,B),even(B).
even(A):-prev(A,B),'$1'(B).
true.
```

Congratulations! You learned your first program with MIL.

## Maze solving

This part of the demo session is based on a paper published at the International
Joint Conferences of Learning and Reasoning (IJCLR) 2024. The published paper is
not open access but you can find a pre-print on arxiv, here:

[From Model-Based Learning to Model-Free Behaviour with Meta-Interpretive Learning](https://arxiv.org/abs/2507.16434)

The code and data for the test scripts we'll see in the demo are in this github
repository:

[IJCLR 2024 Experiments](https://github.com/stassa/ijclr_2024_experiments)

The README in that repository includes instructions to load and run the
test script from the demo.

The path to the test script is as follows:

[test_scripts.pl](https://github.com/stassa/ijclr_2024_experiments/blob/master/louise/lib/grid_master/data/scripts/test_scripts.pl)

In this set of experiments we will see two kinds of maze-solving missions:

1. Seeking: search a grid for an exit tile (marked `E`)

2. Searching: search a grid exhaustively to map it with grid-SLAM

### Seeking mission: 20 x 20 Mage map

To run this experiment execute `test_script/0`. 

This experiment shows an "agent" (a Finite State Controller, as per the
terminology of the paper) represented as an ASCII arrow head searching an
automatically generated ASCII maze in search of the exit tile, marked with `E`.

The maze generator (which was manually defined, not learned) is here:

[maze_generator.pl](https://github.com/stassa/ijclr_2024_experiments/blob/master/louise/lib/grid_master/data/environments/basic_environment/maze_generator.pl)

### Seeking mission (not live): 20 x 20 Mage map

Execute `print_seek_mage/0`.

This experiment shows the result of an agent searching for a maze exit, like in
the previous experiment, except this time we only see the solution, rather than
the agent searching the maze in real time.

### Searching mission: 20 x 20 Mage map

Execute `search_maze_20/0`.

This experiment shows our "agent" exhaustively mapping the maze to create a
complete map with its grid-based SLAM.

## Poker experiments

Poker is a Self-Supervised ILP system, and also a MIL system baesd on TPC, like
Louise. The Self-Supervised ILP setting assumes only positive labelled examples
and zero or more unlabelled examples. Poker can generate its own unlabelled
examples, and label them in order to specialise an initial over-general set of
hypotheses. Unlike earlier MIL systems, Poker doesn't have arbitrary sets of
metarules as a second-order background theory, instead it has a concept of a
Second-Order Definite Normal Form (abbreviated SONF), which is what it sounds
like: an encoding of a normal form in second order logic. Poker comes with two
SONFs so far, one for Context-Free Grammars (CFGs) and one for L-Systems (of
which more later).

The paper introducing Poker was published in AAAI26, and is online here, in
open-acces:

[Self-Supervised Inductive Logic Programming](https://ojs.aaai.org/index.php/AAAI/article/view/39010)

The Poker version we'll see in the demo is the one from the AAAI26 paper's code
supplement, which can be found here:

[aaai_26_experiments](https://github.com/stassa/aaai_26_experiments)

### L-Systems

L-Systems are a grammar formalism distinct from phrase-structure grammars (like
CFGs) and used to describe shapes with branching and self-similarity, like
plants and fractals. The strings generated by an L-System can be interpreted as
drawing commands to draw out such shapes with a suitable interpreter. The
standard way to do that is to interpret them as drawing commands in the Turtle
language. You can read more about Turtle in the Python Turtle library, here:

[turtle — Turtle graphics](https://docs.python.org/3/library/turtle.html)

In the demo session we'll see Poker using its L-Systems SONF, called Lindenmeyer
Normal Form (LNF) to learn an L-System for the Dragon Curve fractal and another
for a fractal plant. We'll use a Python script based on the turtle library to
draw those L-Systems on screen.

The original grammars for both L-Systems can be found in the textbook "The
Algorithmic Beauty of Plants" by Prusinkiewicz and Lindenmayer, online here as a
free download:

[The Algorithmic Beauty of Plants](https://www.algorithmicbotany.org/papers/abop/abop-fm.pdf)

A Python script that translates the output of the L-System grammars learned by
Poker to Turtle notation was not included in the AAAI26 repository. The one we
will see in the demo is here:

[turtle_mapping.py](https://github.com/stassa/vanilla/blob/master/data/poker_examples/turtle_mapping.py)

If you want to run the demo experiments, copy the `turtle_mapping.py` script in
the AAAI26 repository, under the `data/experiments` folder.

### Configure Poker to run the LNF experiment script

1. Edit the main configuration file to choose Poker as the learning system. This
   is the file you got from here:

[configuration.pl](https://github.com/stassa/aaai_26_experiments/blob/master/configuration.pl)

Find the option `learner/2` on line 190 and change it so that it looks like
this:

```
learner(poker,lib(poker/poker)).
%learner(louise,lib(louise/louise)).
```

2. Edit the Poker configuration file to load the LNF experiment script. That is
   the configuration file you got from here:

[lib/poker/poker_configuration.pl](https://github.com/stassa/aaai_26_experiments/blob/master/lib/poker/poker_configuration.pl)

In that file, change lines 64 and 65 so that they look like this:

```
%experiment_file(data('experiments/experiment_script_binary_cgnf.pl'),binary_cgnf).
experiment_file(data('experiments/experiment_script_lnf.pl'),exp_script_lnf).
```

### Start Poker

If you want the IDE and documentation browser as we have seen in the Louise
demo, start Poker by clicking or otherwise invoking `load_project.pl`.

Otherwise start-up SWI-Prolog and load the project without the IDE or browser,
via `load_headless.pl`.

Both those files are in the main Vanilla folder of the AAAI 26 repository:

[load_project.pl](https://github.com/stassa/aaai_26_experiments/blob/master/load_project.pl)

[load_headless.pl](https://github.com/stassa/aaai_26_experiments/blob/master/load_headless.pl)

### Learning a Dragon Curve fractal

Execute `dragon_curve_draw/0`.

### Learning how to draw an artificial "plant"

Execute `abop_plant_a_draw/0`.

This will take a bit more time than the Dragon Curve.

Bibliography
------------

## History of ILP

- [Inductive Logic Programming](https://www.doc.ic.ac.uk/~shm/Papers/ilp.pdf) — Stephen Muggleton, 1991
- [The Origins of ILP: A Prehistoric Tale](https://cgi.cse.unsw.edu.au/~claude/papers/ilp_history.pdf) — Claude Sammut, 1993 ([date source: Google Scholar](https://scholar.google.com/citations?view_op=view_citation&hl=en&user=1KsZREQAAAAJ&cstart=200&pagesize=100&sortby=title&citation_for_view=1KsZREQAAAAJ:0EnyYjriUFMC))
- [ILP: Theory and Methods](https://www.sciencedirect.com/science/article/pii/0743106694900353) — Muggleton and De Raedt, 1994
- [ILP: A Short Look Back and a Longer Look Forward](https://jmlr.org/papers/v4/page03a.html) — Page and Srinivasan, 2003
- [ILP Turns 20: Biography and Future Challenges](https://link.springer.com/article/10.1007/s10994-011-5259-2) — Muggleton et al., 2012
- [Inductive Programming Meets the Real World](https://www.doc.ic.ac.uk/~shm/Papers/indprogreal.pdf) — Gulwani et al., 2015
- [Inductive Logic Programming at 30](https://arxiv.org/abs/2102.10556) — Cropper et al., 2021

## Theory and Practice of ILP

### ILP theory and techniques

- [A Machine-Oriented Logic Based on the Resolution Principle](https://web.stanford.edu/class/linguist289/robinson65.pdf) — Robinson, 1965
- [Automatic Methods of Inductive Inference](https://era.ed.ac.uk/server/api/core/bitstreams/ff08fdbc-d3c1-425d-881b-755c572d0342/content) — Gordon Plotkin's thesis, 1972
- [Algorithmic Program Debugging](https://pdfyl.ertongbook.com/33/31612795.pdf) — Ehud Shapiro's thesis, 1982
- [Machine Invention of First-Order Predicates by Inverting Resolution](https://www.doc.ic.ac.uk/~shm/Papers/cigol.pdf) — Muggleton and Buntine, 1988
- [Flattening and Saturation: Two Representation Changes for Generalization](https://link-proxy.springer.com/content/pdf/10.1023/A%3A1022678217288.pdf) — Rouveirol, 1994
- [Inverse Entailment and Progol](https://www.doc.ic.ac.uk/~shm/Papers/InvEnt.pdf) — Muggleton, 1995
- [Which hypotheses can be found with inverse entailment?](https://link.springer.com/chapter/10.1007/3540635149_58) — Yamamoto, 2005; unfortunately not open access.
- [Propositionalization and Embeddings: Two Sides of the Same Coin](https://arxiv.org/abs/2006.04410) — Lavrač, 2020

### Recursion and predicate invention

- [On the Utility of Predicate Invention in ILP](https://link.springer.com/chapter/10.1007/3-540-57868-4_64) — Stahl, 1994
- [The Appropriateness of Predicate Invention as Bias Shift Operation in ILP](https://link.springer.com/article/10.1023/A:1022638219164) — Stahl, 1995
- [Inductive Synthesis of Recursive Logic Programs: Achievements and Prospects](https://www.sciencedirect.com/science/article/pii/S074310669900028X) — Flener and Yilmaz, 1999

### Probabilistic ILP and statistical relational learning

- [Statistical Relational Learning](https://lirias.kuleuven.be/retrieve/cd44c497-1c99-4d69-92c3-8e1ec715e2fb/) — De Raedt and Kersting, 1996
- [Probabilistic Inductive Logic Programming](https://people.csail.mit.edu/kersting/ecmlpkdd05_pilp/pilp.pdf) — De Raedt and Kersting, 2005
- [Markov Logic Networks](https://homes.cs.washington.edu/~pedrod/papers/mlj05.pdf) — Richardson and Domingos, 2006
- [Statistical Relational Learning and Neuro-Symbolic AI: What Does First-Order Logic Offer?](https://arxiv.org/abs/2306.13660v1) — Belle, 2023

### New wave of ILP

- [Meta-Interpretive Learning of Higher-Order Dyadic Datalog: Predicate Invention Revisited](https://link.springer.com/article/10.1007/s10994-014-5471-y) — Muggleton et al., 2015
- [Inductive Learning of Answer Set Programs](https://wp.doc.ic.ac.uk/arusso/wp-content/uploads/sites/47/2015/01/ILASP.pdf) — Law et al., 2014
- [Learning Explanatory Rules from Noisy Data](https://arxiv.org/abs/1711.04574) — Evans and Grefenstette, 2018
- [Syntax-Guided Synthesis of Datalog Programs](https://pages.cs.wisc.edu/~aws/papers/fse18b.pdf) — Lee et al., 2018
- [Learning Relational Representations with Auto-encoding Logic Programs](https://ijcai.org/Proceedings/2019/842) — Dumancic et al., 2019
- [Abductive Knowledge Induction from Raw Data](https://ijcai.org/proceedings/2021/0254.pdf) — Muggleton and Dai, 2021
- [Learning Logic Programs by Explaining Their Failures](https://link.springer.com/article/10.1007/s10994-023-06358-1) — Morel and Cropper, 2023

## ILP Systems

- [Aleph](https://www.cs.ox.ac.uk/activities/programinduction/Aleph/aleph.html) — A historic system that is still the measuring stick of much ILP work.
- [cProgol](https://github.com/sum1kawa/progol) — Good luck compiling this.
- [Metagol](https://github.com/metagol/metagol) — Try to ignore the scary header at the top of the README.
- [Popper](https://github.com/logic-and-learning-lab/Popper/)
- [cplint](https://github.com/friguzzi/cplint) - A probabilistic ILP system
