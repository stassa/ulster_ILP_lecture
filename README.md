A Hands-on Introduction to Inductive Logic Programming
================================================================================

Table of Contents
-----------------

- [Lecture Notes](#lecture-notes)
- [Live Coding Session](#live-coding-session)
- [Demo Session](#demo-session)
- [Bibliography](#bibliography)


Live Coding Session
-------------------

In this part of the lecture we will hand-code a prototype MIL learning system.
We will call this system Vanilline, because it's based on a "vanilla" Prolog
meta-interpreter.

The source code for the live coding session is in src/vanilline.pl and the data
we will use to train and test it is in data/path.pl.

### A "vanilla" Prolog meta-interpreter

A Prolog meta-interpreter is an interpreter for Prolog written in Prolog. The
simplest and most straight-forward Prolog meta-interpreter is as follows:

```prolog
prove(true):-
        !.
prove((L,Ls)):-
        prove(L)
        ,prove(Ls).
prove(L):-
        L \= (_,_)
        ,L \= true
        ,clause(L,B)
        ,prove(B).
```

This is usually referred-to as a "vanilla" Prolog meta-interpreter. That's
because it doesn't do anything special and in English the standard version of a
thing is called "vanilla", probably because the standard ice-cream taste is
vanilla. For example, if you play Magic:the Gathering, you'll know that
creatures without Abilities are called "vanilla".

The vanilla Prolog meta-interpreter may not do anything special but it does
something very useful, from a didactic point of view: it exposes the structure
of SLD-Resolution, at least in its implementation as a Depth-First Search. Let's
look at the clauses of `prove/1` in turn:

```prolog
prove(true):-
        !.
```

This is very much what it looks like: if we find the atom "true" it means we
have proved what we were trying to prove. It's useful to remember that facts are
represented in the Prolog database as clauses with the fact as the head and the
atom "true" as the body. For example, the fact `barks(dog,in_the_night)` is
represented as the clause `barks(dog,in_the_night):- true`. Since our
meta-interpreter is picking clauses apart from their head to their body, if we
find the atom `true` it means we just be-headed a fact. And since facts are
unconditionally true we know that no further proof is needed, or, in other
words, we know that we have reached a leaf in our proof-tree.

The second clause is also uncomplicated:

```prolog
prove((L,Ls)):-
        prove(L)
        ,prove(Ls).
```

This clause splits the proof in two branches: one for the literal `L` and one
for the remaining literals `Ls`. The data structure `(L,Ls)` can be seen as a
LIFO stack, with `L` the element we pop from the stack. As we will see in the
next clause, once we prove `L`, we will push its child branches to the stack.
This makes it very clear that we are doing a Depth-First Search (DFS; since a
DFS is what you get when you iterate through a stack).

The last clause is where all the magic happens:

```prolog
prove(L):-
        L \= (_,_)
        ,L \= true
        ,clause(L,B)
        ,prove(B).
```

The fist two literals of the clause, `L \= (_,_)` and `L \= true` are simple
guards to ensure that we are only processing a single literal, not the entire
stack, and that this literal is not the atom `true`. That serves to ensure that
we only reach this clause from the first literal of the second clause (the
branching clause). We could achieve the same result with a cut or two, but this
way we allow our meta-interpreter to backtrack and get more results if needed.

The third literal is a call to `clause/2`. This is a built-in predicate that
effectively searches the program database for a clause with a head literal that
matches its first argument and a body that matches its second argument. In
`prove/1` we bind the literal we are currently proving, `L`, to the head of
`clause/2` and retrieve the body of a clause in the database that has `L` as its
head. The body of that clause, bound to varialbe `B`, is now either the atom
`true` (if `L` is a fact in the database) or a data structure of the following
form:

```
(B1, B2, ..., Bn)
```

Observe that this matches exactly the data structure in the first argument of
the head of the second clause of `prove/1`, in other words, the stack of
literals that we want to prove in LIFO order. The effect of all this is that we
have matched the head of a clause in the database with the literal we are
currently proving and we are now going to continue the proof recursively with
the literals in the body of that clause.

If the body of the clause with `L` at its head is `true` instead what will
happen is that the meta-interpreter will reach its first clause and that will
end one branch of the proof. Then the meta-interpreter will backtrack and
continue from the second literal in the body of the branching clause, to prove
the literals remaining on the stack.

And that's it. That's how a vanilla Prolog meta-interpreter works and that's how
SLD-Resolution is implemented as a DFS.

One thing to keep in mind is that the vanilla Prolog meta-interpreter "cheats"
by design, in that it uses Prolog's already built-in unification to pick apart a
clause, literal-by-literal; and also its built-in, unification-based database
search in `clause/2` to find clauses whose heads unify with the current literal
to be proved (`L`). If we wanted to implement Prolog's DFS in a different
language we'd have to implement all that functionality in that other language
from scratch.

### Testing prove/1

`prove/1` can be called just like the Prolog interpreter: we pass it a goal to
begin the proof and press "enter". Here's what that looks like:

```prolog
?- _Goal = barks(X,Y), prove(_Goal).
X = dog,
Y = in_the_night
.
```

I totally made that query up, but now let's try running `prove/1` in SWI-Prolog.
We'll use the `path/2` program in `data/path.pl`. That is a very simple graph
traversal program that looks like this:

```prolog
path(X,Y):- edge(X,Y).
path(X,Y):- edge(X,Z), path(Z,Y).
```

The structure of the graph we'll traverse is encoded in the `edge/2` facts in
the same file. They look like this:

```prolog
edge(a,b).
edge(a,c).
edge(c,d).
edge(d,e).
edge(e,f).
```

If you want to visualise the graph you can look at the image path.jpeg in the
output folder. That image was created with graphviz and the dot file from which
it was produced is in `data/path.dot`.

Here's what happens if we make a query to `path/2` using our `prove/1`
meta-interpreter:

```prolog
36 ?- _G = path(X,Y), prove(_G).
X = a,
Y = b ;
X = a,
Y = c ;
X = c,
Y = d ;
X = d,
Y = e ;
X = e,
Y = f ;
X = a,
Y = d ;
X = a,
Y = e ;
X = a,
Y = f ;
X = c,
Y = e ;
X = c,
Y = f ;
X = d,
Y = f ;
false.
```

So our interpreter has found all the paths through the graph defined by `edge/2`
facts. Or, here's what happens if we ask for paths from or to a specific vertex
in the graph:

```prolog
9 ?- _G = path(a,Y), prove(_G).
Y = b ;
Y = c ;
Y = d ;
Y = e ;
Y = f ;
false.

10 ?- _G = path(X,c), prove(_G).
X = a ;
false.

```

If you want you can check that you get the same results if you call `path/2` in
the Prolog listener directly:

```prolog
38 ?- path:path(X,Y).
X = a,
Y = b ;
X = a,
Y = c ;
X = c,
Y = d ;
X = d,
Y = e ;
X = e,
Y = f ;
X = a,
Y = d ;
X = a,
Y = e ;
X = a,
Y = f ;
X = c,
Y = e ;
X = c,
Y = f ;
X = d,
Y = f ;
false.

11 ?- path:path(a,Y).
Y = b ;
Y = c ;
Y = d ;
Y = e ;
Y = f ;
false.

12 ?- path:path(X,c).
X = a ;
false.
```

### Encapsulation

In the previous sections we saw that in MIL we use second-order definite
clauses, like `P(X,Y):- Q(X,Z), R(Z,Y)` which we call "metarules" for brevity,
to raise SLD-Resolution to the second order of logic. Prolog cannot natively
handle such clauses, nor can our `prove/1` meta-intepreter, since it, too, is
written in Prolog and Prolog is not a second-order language.

In order for Prolog and `prove/1` to be able to resolve with metarules we have
to turn metarules into first-order clauses that Prolog can handle. We do this by
a process of "encapsulation" that we also apply to the first-order background
theory (BT) so that the metarules and the first order BT can unify and resolve
with each otehr.

For now, let's just see how encapsulation works with a first-order program. This
is the encapsulated version of `path/2` and `edge/2`:

```prolog
m(edge,a,b).
m(edge,a,c).
m(edge,c,d).
m(edge,d,e).
m(edge,e,f).

m(path,X,Y):- m(edge,X,Y).
m(path,X,Y):- m(edge,X,Z), m(path,Z,Y).
```

So what we did here is that we took each literal in a clause and basically
wrapped it in a new pair of parentheses and gave it a new predicate symbol `m`.
This predicate symbol is entirely arbitrary and we don't need to discuss it
further. Encapsulation doesn't change the meaning of a logic program. Everything
that the program could prove before, it still can, except that the facts that
are subject to a proof are also encapsulated.

Here's how we can call `prove/1` with the encapsulated version of `path/2`:

```prolog
27 ?- _G = m(path,X,Y), prove(_G).
X = a,
Y = b ;
X = a,
Y = c ;
X = c,
Y = d ;
X = d,
Y = e ;
X = e,
Y = f ;
X = a,
Y = d ;
X = a,
Y = e ;
X = a,
Y = f ;
X = c,
Y = e ;
X = c,
Y = f ;
X = d,
Y = f ;
false.

28 ?- _G = m(path,a,Y), prove(_G).
Y = b ;
Y = c ;
Y = d ;
Y = e ;
Y = f ;
false.

29 ?- _G = m(path,X,c), prove(_G).
X = a ;
false.
```

If you want you can check that these are the same results we got with the
un-encapsulated version of `path/2` and also that querying the encapsulated
version with the SWI-Prolog top-level (instead of `prove/1`) gives you the same
results.

### Where do metarules come from?

The source code for the live coding session includes an encapsulation library
under `lib/encapsulation.pl`. We won't live-code that library because it's quite
a bit of code. On the other hand, encapsulation is quite straight-forward.
Here's how it works on the clauses of `path/2` (the un-encapsulated version):

```prolog
31 ?- _Cs = [ (path(X1,Y1):- edge(X1,Y1)), (path(X2,Y2):- edge(X2,Z2), path(Z2,Y2)) ], encapsulated_clauses(_Cs,Es).
Es = [(m(path, X1, Y1):-m(edge, X1, Y1)), (m(path, X2, Y2):-m(edge, X2, Z2), m(path, Z2, Y2))].
```

Note that we had to "name apart" the variables in the program to avoid them all
getting smooshed up together and being bound to each other for the rest of the
program.

The source code for the live coding section also includes a "lifting" library.
That is another long but straight-forward bit of Prolog code that goes through
each clause in a program and replaces all the ground terms with variables.
Here's how it works on `edge/2` facts:

```prolog
36 ?- findall(edge(X,Y),path:edge(X,Y),Es), lifted_program(Es,Ls), numbervars(Ls).
Es = [edge(a, b), edge(a, c), edge(c, d), edge(d, e), edge(e, f)],
Ls = [edge(A, B), edge(A, C), edge(C, D), edge(D, E), edge(E, F)].
```

All the vertex constants have been replaced with variables but otherwise the
structure of the graph is preserved. It has only been "lifted" to a higher
order (i.e. from full-ground, propositional logic to the first-order).

You might wonder what is this `numbervars/1` predicate doing there. This is a
built-in that *skolemizes* literals. You can think of it as replacing variables
with numbered terms. You can see those terms if you print out the skolemized
literals with the built-in `write_canonical/1`:

```prolog
41 ?- findall(edge(X,Y),path:edge(X,Y),Es), lifted_program(Es,Ls), numbervars(Ls), write_canonical(Ls).
[edge('$VAR'(0),'$VAR'(1)),edge('$VAR'(0),'$VAR'(2)),edge('$VAR'(2),'$VAR'(3)),edge('$VAR'(3),'$VAR'(4)),edge('$VAR'(4),'$VAR'(5))]
Es = [edge(a, b), edge(a, c), edge(c, d), edge(d, e), edge(e, f)],
Ls = [edge(A, B), edge(A, C), edge(C, D), edge(D, E), edge(E, F)].
```

This is kind of advanced though so for the time being just keep in mind that we
use `numbervars/1` to pretty-print the result of variabilisation. If we didn't
use `numbervars/1` the top-level would print each variable as an anonymous
variable:

```prolog
42 ?- findall(edge(X,Y),path:edge(X,Y),Es), lifted_program(Es,Ls).
Es = [edge(a, b), edge(a, c), edge(c, d), edge(d, e), edge(e, f)],
Ls = [edge(_A, _), edge(_A, _B), edge(_B, _C), edge(_C, _D), edge(_D, _)].
```

And while this is actually the same thing it just makes it harder to read.

Suppose we do the same thing with the clauses of `path/2`. What do you think
will happen?

As with encapsulation we name variables apart and use `numbervars/1` to
pretty-print the variables at the top-level:

```prolog
43 ?- _Cs = [ (path(X1,Y1):- edge(X1,Y1)), (path(X2,Y2):- edge(X2,Z2), path(Z2,Y2)) ], lifted_program(_Cs,Ls), numbervars(Ls).
Ls = [(path(A, B):-edge(A, B)), (path(C, D):-edge(C, E), path(E, D))],
X1 = A,
Y1 = B,
X2 = C,
Y2 = D,
Z2 = E.
```

This time we get new bindings of the variables in `path/2`. That's because
-remember- we have replaced each variable with a Skolem function. We can again
use `write_canonical/1` to reveal those Skolem functions:

```prolog
44 ?- _Cs = [ (path(X1,Y1):- edge(X1,Y1)), (path(X2,Y2):- edge(X2,Z2), path(Z2,Y2)) ], lifted_program(_Cs,Ls), numbervars(Ls), write_canonical(Ls).
[:-(path('$VAR'(0),'$VAR'(1)),edge('$VAR'(0),'$VAR'(1))),:-(path('$VAR'(2),'$VAR'(3)),','(edge('$VAR'(2),'$VAR'(4)),path('$VAR'(4),'$VAR'(3))))]
Ls = [(path(A, B):-edge(A, B)), (path(C, D):-edge(C, E), path(E, D))],
X1 = A,
Y1 = B,
X2 = C,
Y2 = D,
Z2 = E.
```

What is all this to do with metarules? Suppose we do both things at once:
encapsulate the clauses of `path/2` and then variabilise the result. What would
happen then?

```prolog
45 ?- _Cs = [ (path(X1,Y1):- edge(X1,Y1)), (path(X2,Y2):- edge(X2,Z2), path(Z2,Y2)) ], encapsulated_clauses(_Cs,Es), lifted_program(Es,Ls), numbervars(Ls), write_canonical(Ls).
[:-(m('$VAR'(0),'$VAR'(1),'$VAR'(2)),m('$VAR'(3),'$VAR'(1),'$VAR'(2))),:-(m('$VAR'(0),'$VAR'(4),'$VAR'(5)),','(m('$VAR'(3),'$VAR'(4),'$VAR'(6)),m('$VAR'(0),'$VAR'(6),'$VAR'(5))))]
X1 = B,
Y1 = C,
X2 = E,
Y2 = F,
Z2 = G,
Es = [(m(path, B, C):-m(edge, B, C)), (m(path, E, F):-m(edge, E, G), m(path, G, F))],
Ls = [(m(A, B, C):-m(D, B, C)), (m(A, E, F):-m(D, E, G), m(A, G, F))].
```

Here's what happened: the lifting procedure replaced each occurrence of the
predicate symbols `path` and `edge` in the encapsulated `path/2` program with a
new variable:

```prolog
m(A, B, C):-m(D, B, C)
m(A, E, F):-m(D, E, G), m(A, G, F)
```

If we transformed this encapsulated clause back to a non-encapsualted one, this
is what it would look like:

```prolog
A(B,C):- D(B,C)
A(E,F):- D(E,G), A(G,F)
```

These two clauses are like the essense of the `path/2` program, and also the
essense of many more programs that look like `path/2`, that have the same
structure, but different meaning because they have different predicate symbols.

In a sense we have arrived at a high-level abstraciton -in fact, a second-order
abstraction- of the `path/2` progam that has revealed a higher order structure
that we can use to construct many more programs isomoprhic to `path/2`. Can you
think of any? 

How about an ancestor program? What if we replaced the variable `A` with
"ancestor" and the variable `D` with `parent`? Then we'd have:

```prolog
ancestor(B,C):- parent(B,C)
ancestor(E,F):- parent(E,G), ancestor(G,F)
```

And now instead of walking over some nameless graph of a's and b's we can walk
over a family tree (assuming we have `parent/2` facts where we had `edge/2` ones
before).

The two clauses that we got from encapsulating and variabilising `path/2` are
the two metarules that we call "Chain" and "Identity" in the MIL literature.
They correspond to second-order definitions of transitivity (if a = b and b = c
then a = c) and reflexivity (a = a) respectively.

### Resolution with metarules

Prolog can deal with encapsulated metarules in the same way it can with any
other set of first-order clauses. The same goes for our `prove/1`
meta-interpreter.

We'll now go to `data/path.pl` and replace the two clauses of the encapsulted
`path/2` program with the two metarules, Chain and Identity.

We comment out:

```prolog
%m(path,X,Y):- m(edge,X,Y).
%m(path,X,Y):- m(edge,X,Z), m(path,Z,Y).
```

And uncomment:

```prolog
m(_P,X,Y):- m(_Q,X,Y).
m(P,X,Y):- m(_Q,X,Z), m(P,Z,Y).
```

Now our encapsulated program, taken all together, looks like this:

```prolog
m(edge,a,b).
m(edge,a,c).
m(edge,c,d).
m(edge,d,e).
m(edge,e,f).

m(_P,X,Y):- m(_Q,X,Y).
m(P,X,Y):- m(_Q,X,Z), m(P,Z,Y).
```

This is no longer a first-order logic program. It's a higher-order logic progam,
consisting of a set of second-order definite program clauses. What happens if we
query it with `prove/1`?

```prolog
49 ?- _G = m(path,X,c), prove(_G).
X = a ;
X = a ;
X = a ;
X = a ;
X = a ;
X = a ;
X = a ;
X = a ;
X = a ;
X = a ;
X = a ;
X = a .
```

Woa! What happened here? What happened is that while the higher-order program
maintains the semantics of the first-order `path/2` program, the second-order
clauses in the higher order program, in other words the "metarules", can resolve
with themselves and the encapsulated `edge/2` facts *for ever*. What we see is
the result of an infinite-depth resolution. At this point it's not an infinite
recursion because the proof reaches a leaf every time m(path,X,c) is true, but
there are still infinitely many paths to the same proof. Those paths are all
essentially the same but they are still infinitely many.

### Exposing Resolution

I think if you try `_G = m(path,X,Y)` with the metarules you'll show that a
great many more path/2 atoms are entailed by the metarules than are by the
first-order program. You can parlay that into an explanation of the higher order
program with metarules including in itself many first-order programs.


Bibliography
------------

## 1. History of ILP

- [The Origins of ILP: A Prehistoric Tale](https://cgi.cse.unsw.edu.au/~claude/papers/ilp_history.pdf) — Claude Sammut, 1993 ([date source: Google Scholar](https://scholar.google.com/citations?view_op=view_citation&hl=en&user=1KsZREQAAAAJ&cstart=200&pagesize=100&sortby=title&citation_for_view=1KsZREQAAAAJ:0EnyYjriUFMC))
- [ILP Turns 20: Biography and Future Challenges](https://link.springer.com/article/10.1007/s10994-011-5259-2) — Muggleton et al., 2012
- [Inductive Logic Programming at 30](https://arxiv.org/abs/2102.10556) — Cropper et al., 2021
- [Inductive Logic Programming](https://www.doc.ic.ac.uk/~shm/Papers/ilp.pdf) — Stephen Muggleton, 1991
- [ILP: A Short Look Back and a Longer Look Forward](https://jmlr.org/papers/v4/page03a.html) — Page and Srinivasan, 2003
- [ILP: Theory and Methods](https://www.sciencedirect.com/science/article/pii/0743106694900353) — Muggleton and De Raedt, 1994
- [Inductive Programming Meets the Real World](https://www.doc.ic.ac.uk/~shm/Papers/indprogreal.pdf) — Gulwani et al., 2015

## 2. Theory and Practice of ILP

### 2.1 ILP theory and techniques

- [A Machine-Oriented Logic Based on the Resolution Principle](https://web.stanford.edu/class/linguist289/robinson65.pdf) — Robinson, 1965
- [Automatic Methods of Inductive Inference](https://era.ed.ac.uk/server/api/core/bitstreams/ff08fdbc-d3c1-425d-881b-755c572d0342/content) — Gordon Plotkin's thesis, 1972
- [Algorithmic Program Debugging](https://pdfyl.ertongbook.com/33/31612795.pdf) — Ehud Shapiro's thesis, 1982
- [Machine Invention of First-Order Predicates by Inverting Resolution](https://www.doc.ic.ac.uk/~shm/Papers/cigol.pdf) — Muggleton and Buntine, 1988
- [Inverse Entailment and Progol](https://www.doc.ic.ac.uk/~shm/Papers/InvEnt.pdf) — Muggleton, 1995
- [Flattening and Saturation: Two Representation Changes for Generalization](https://link-proxy.springer.com/content/pdf/10.1023/A%3A1022678217288.pdf) — Rouveirol, 1994
- [Propositionalization and Embeddings: Two Sides of the Same Coin](https://arxiv.org/abs/2006.04410) — Lavrač, 2020

### 2.2 Recursion and predicate invention

- [Inductive Synthesis of Recursive Logic Programs: Achievements and Prospects](https://www.sciencedirect.com/science/article/pii/S074310669900028X) — Flener and Yilmaz, 1999
- [On the Utility of Predicate Invention in ILP](https://link.springer.com/chapter/10.1007/3-540-57868-4_64) — Stahl, 1994
- [The Appropriateness of Predicate Invention as Bias Shift Operation in ILP](https://link.springer.com/article/10.1023/A:1022638219164) — Stahl, 1995

### 2.3 Probabilistic ILP and statistical relational learning

- [Statistical Relational Learning](https://lirias.kuleuven.be/retrieve/cd44c497-1c99-4d69-92c3-8e1ec715e2fb/) — De Raedt and Kersting, 1996
- [Probabilistic Inductive Logic Programming](https://people.csail.mit.edu/kersting/ecmlpkdd05_pilp/pilp.pdf) — De Raedt and Kersting, 2005
- [Markov Logic Networks](https://homes.cs.washington.edu/~pedrod/papers/mlj05.pdf) — Richardson and Domingos, 2006
- [Statistical Relational Learning and Neuro-Symbolic AI: What Does First-Order Logic Offer?](https://arxiv.org/abs/2306.13660v1) — Belle, 2023

### 2.4 New wave of ILP

- [Meta-Interpretive Learning of Higher-Order Dyadic Datalog: Predicate Invention Revisited](https://link.springer.com/article/10.1007/s10994-014-5471-y) — Muggleton et al., 2015
- [Learning Logic Programs by Explaining Their Failures](https://link.springer.com/article/10.1007/s10994-023-06358-1) — Morel and Cropper, 2023
- [Inductive Learning of Answer Set Programs](https://wp.doc.ic.ac.uk/arusso/wp-content/uploads/sites/47/2015/01/ILASP.pdf) — Law et al., 2014
- [Learning Explanatory Rules from Noisy Data](https://arxiv.org/abs/1711.04574) — Evans and Grefenstette, 2018
- [Syntax-Guided Synthesis of Datalog Programs](https://pages.cs.wisc.edu/~aws/papers/fse18b.pdf) — Lee et al., 2018
- [Abductive Knowledge Induction from Raw Data](https://ijcai.org/proceedings/2021/0254.pdf) — Muggleton and Dai, 2021
- [Learning Relational Representations with Auto-encoding Logic Programs](https://ijcai.org/Proceedings/2019/842) — Dumancic et al., 2019

## 3. ILP Systems

- [Aleph](https://www.cs.ox.ac.uk/activities/programinduction/Aleph/aleph.html) — A historic system that is still the measuring stick of much ILP work.
- [cProgol](https://github.com/sum1kawa/progol) — Good luck compiling this.
- [Metagol](https://github.com/metagol/metagol) — Try to ignore the scary header at the top of the README.
- [Popper](https://github.com/logic-and-learning-lab/Popper/)
- [cplint](https://github.com/friguzzi/cplint)
