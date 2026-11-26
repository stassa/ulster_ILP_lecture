:-module(ackermann, [m/4
                    ,m/2
                    ,m/3
                    ,ackermann_examples/3
                    ,ack_th/3
                    ]).

/** <module> Learn the Ackermann function with Vanilline.

In this experiment we see how Vanilline can learn a version of the
Ackermann Function in Prolog.  However, the learned function is
over-specialised because Vanilline stores ground clauses in its
accumulator of refutation sequences.  Vanilla, which only stores
meta-substitutions of second-order variables in metarules does not
suffer from the same problem.

1. The Ackermann-Péter function

The version of the Ackermann function we'll try to learn with Vanilline
is the Ackermann-Péter function.  You can read more about it, and about
the Ackermann function in general, on wikipedia:

https://en.wikipedia.org/wiki/Ackermann_function

Or you can watch the Computerphile episode:

https://www.youtube.com/watch?v=i7sm9dzFtEI


1. The Ackermann function in Prolog.

In Prolog the Ackermann-Péter function, or rather an equivalent
relational version, is most simply defined as follows:

==
% Program 1
ack(0,N,s(N)).
ack(s(M),0,P):- ack(M,s(0),P).
ack(s(M),s(N),P):- ack(s(M),N,S), ack(M,S,P).
==

The above predicate cannot be learned with Meta-Interpretive Learning in
that form.  That is because of functional arguments of the form s(N)
which cannot be bound to metarule variables, because Metarules are
datalog and have no variables quantified over function symbols.

Instead we can learn an equivalent predicate with "flattening", an ILP
technique thsy replaces functional arguments with new literals.  The
following is a flattened version of our Program 1.  This prorgram was
learned by Louise:

==
% Program 2
?- time(learn(ack/3)).
ack(A,B,C):-p(A,D),p(B,E),ack(A,E,F),ack(D,F,C).
ack(A,B,C):-zero(A),p(C,B).
ack(A,B,C):-p(A,D),zero(B),one(E),ack(D,E,C).
% 42,774 inferences, 0.000 CPU in 0.009 seconds (0% CPU, Infinite Lips)
true.
==

If you squint a bit you'll be able to see that the predicates p/2,
zero/1 and one/1 are now replacing the s(N) Peano functions in Program
1. Otherwise the two programs are equivalent in that they entail the
same set of atoms.  They are both relational versions of the
Ackermann-Péter function.

The zero/1, one/1 and p/2 predicates are defined as follows:

==
% Program 3
zero(0).

one(s(0)).

p(s(0),0).
p(s(s(N)),s(N)):-
        p(s(N),N).
==

We'll use these three predicates as a background theory for Vanilline.

We'll also use these three metarules:

==
% Program 4

%'P(x,y,z):- Q(x),R(z,y)'.
m(_P,X,Y,Z):-m(_Q,X),m(_R,Z,Y).

%'P(x,y,z):- Q(x,u),Q(y,v),P(x,v,w),P(u,w,z)'.
m(P,X,Y,Z):- m(Q,X,U),m(Q,Y,V),m(P,X,V,W),m(P,U,W,Z).

%'P(x,y,z):- Q(x,u),R(y),S(v),P(u,v,z)'.
m(P,X,Y,Z):-m(_Q,X,U),m(_R,Y),m(_S,V),m(P,U,V,Z).
==

The three metarules above were created manually to match exactly the
clauses of our target theory with flattening, as listed in Program 2.
This is just a test to see if Vanilline can learn such a complex
program.  As we'll see, it can't.


2.  We start by trying to learn ack/3 with Vanilline.  To simplify the
top-level query, we use the prove_super/3 predicate that calls
Vanilline and then excapsulates and lifts its output, and prints it in
the SWI-Prolog console:

==
% Program 5
?- _L = 6, _Sig = [ack/3], _E = m(ack,s(0),s(s(0)),s(s(s(s(0))))), prove_super(_E,_L,_Sig).
ack(A,A,B):-p(A,C),p(A,C),ack(A,C,D),ack(C,D,B).
ack(A,B,C):-zero(A),p(C,B).
ack(A,B,C):-p(A,B),zero(B),one(A),ack(B,A,C).
ack(A,B,C):-p(A,D),p(B,A),ack(A,A,E),ack(D,E,C).
true ;
false.
==


3. Overspecialization

OK, so we've learned ...  something, but what we learned turns out to be
over-specialised.

We can test the learned ack/3 by copy/pasting it in this file, which
also includes a copy of the target theory in Program 1.  This way we can
compare the output of the two programs.  In the following we use peano/2
to translate between integers and Peano notation to avoid manual
translation, which is arduous and error prone.

==
% Test 1

?- _S = ackermann, _N = 1, _M = 2, _S:peano(_N,N), _S:peano(_M,M), _S:ack_th(N,M,P), _S:ack(N,M,P_), _S:peano(Q,P_), !.
N = s(0),
M = s(s(0)),
P = P_, P_ = s(s(s(s(0)))),
Q = 4.

?- _S = ackermann, _N = 2, _M = 3, _S:peano(_N,N), _S:peano(_M,M), _S:ack_th(N,M,P), _S:ack(N,M,P_), _S:peano(Q,P_), !.
false.

?- _S = ackermann, _N = 3, _M = 3, _S:peano(_N,N), _S:peano(_M,M), _S:ack_th(N,M,P), _S:ack(N,M,P_), _S:peano(Q,P_), !.
false.

?- _S = ackermann, _N = 3, _M = 4, _S:peano(_N,N), _S:peano(_M,M), _S:ack_th(N,M,P), _S:ack(N,M,P_), _S:peano(Q,P_), !.
false.
==

As we can see, the learned ack/3 and our target theory, in ack_th/3,
only agree on one of the test instances of the Peter-Ackermann function.


4. More examples

We can try to learn with a different example, e.g.  N = 2, M = 3.  We
can use the predicate ackermann_examples/2 to generate such examples
quickly:

==
% Program 6

127 ?- ackermann:ackermann_examples([1-2,2-3,3-3,3-4],_Es), maplist(writeln,_Es).
m(ack,s(0),s(s(0)),s(s(s(s(0)))))
m(ack,s(s(0)),s(s(s(0))),s(s(s(s(s(s(s(s(s(0))))))))))
m(ack,s(s(s(0))),s(s(s(0))),s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(0))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))
m(ack,s(s(s(0))),s(s(s(s(0)))),s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(s(0))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))
true.
==

Clearly, we don't want to have to write all that by hand.  It's like
LISP!

The ackerman_examples/2 predicate uses the target theory, asserted into
this file as ack_th/3 to generate examples so we can pass its output to
our learned ack/3 directly and see if it's accepted.

Let's try to learn with N = 2, M = 3.  Note that this time we set the
last argument of ackermann_examples/3 to "true" to generate
encapsulated examples, as required by Vanilline:

==
% Program 7

168 ?- _L = 45, _Sig = [ack/3], ackermann:ackermann_examples([2-3],[E],true), prove_super(E,_L,_Sig).
ack(A,A,B):-p(A,C),p(A,C),ack(A,C,D),ack(C,D,B).
ack(A,B,C):-zero(A),p(C,B).
ack(A,B,C):-p(A,B),zero(B),one(A),ack(B,A,C).
ack(A,B,C):-p(A,B),p(B,D),ack(A,D,E),ack(B,E,C).
ack(A,B,C):-p(A,D),zero(B),one(D),ack(D,D,C).
ack(A,B,C):-p(A,D),p(B,A),ack(A,A,E),ack(D,E,C).
ack(A,B,C):-p(A,D),p(B,E),ack(A,E,F),ack(D,F,C).
E = m(ack, s(s(0)), s(s(s(0))), s(s(s(s(s(s(s(s(s(0)))))))))) ;
false.
==

Now this looks wrong.  We can test it using ackermann_examples/2:

==
% Test 2

163 ?- ackermann:ackermann_examples([1-2,2-3,3-3,3-4],_Es,false), member(E,_Es), once( ackermann:E ).
E = ack(s(0), s(s(0)), s(s(s(s(0))))) ;
E = ack(s(s(0)), s(s(s(0))), s(s(s(s(s(s(s(s(s(0)))))))))) ;
false.
==

It looks like our ack/3 only accepts two of the 4 examples generated by
ack_th/3. So it's over-specialised.


4. Discussion

Why is Vanilline over-specialising this way?  We've seen that Louise can
learn a correct program for ack/3, in our Program 2 above.  Louise is
built on top of Vanilla, a complete MIL engine that does not store
ground clauses, like Vanilline.  Instead Vanilal only keeps the
meta-substitutions of the existentially quantified variables in
metarules.  If the proof succeeds, Vanilla applies those
meta-substitutions to their respective metarules, replacing the
corresponding variables with predicate symbols or constants.  This way
the meta-interpreter is free to bind variables as necessary to complete
a proof, instead of being forced to keep the substitutions of variables
it finds in the first successful branch, as in Vanilline.

This will probably make more sense if you have the time and energy to
trace the execution of Vanilline and also Vanilla.  However, this is a
lot of work!  So for now just keep in mind that Vanilline is incomplete,
while Vanilla is not.  Vanilline is great for educational purposes but
Vanilla is the one that should be used for real work.

*/


                /*******************************
                *        TRAINING DATA         *
                *******************************/

% Metarules.

%'P(x,y,z):- Q(x),R(z,y)'.
m(_P,X,Y,Z):-m(_Q,X),m(_R,Z,Y).

%'P(x,y,z):- Q(x,u),Q(y,v),P(x,v,w),P(u,w,z)'.
m(P,X,Y,Z):- m(Q,X,U),m(Q,Y,V),m(P,X,V,W),m(P,U,W,Z).

%'P(x,y,z):- Q(x,u),R(y),S(v),P(u,v,z)'.
m(P,X,Y,Z):-m(_Q,X,U),m(_R,Y),m(_S,V),m(P,U,V,Z).

%  Background theory
m(zero,0).
m(one,s(0)).

m(p,s(0),0).
m(p,s(s(N)),s(N)):-
        m(p,s(N),N).

% Examples

%!      ackermann_examples(+Args,-Examples,+Encapsulated) is det.
%
%       Generate a list of ack/3 Examples.
%
%       Args is a list of key-value pairs N-M, where N and M are the two
%       inputs to ack/3.
%
%       Examples is a list of ack/3 terms with their respective
%       arguments in Peano notation.
%
%       Encapsulation is a boolean denoting whether Examples should be
%       encapsulated (true) or not (false).  Use "true" to train,
%       "false" to test.
%
ackermann_examples(NMs,Es,Ex):-
        findall(E_
               ,(member(N-M,NMs)
                ,peano(N,N_)
                ,peano(M,M_)
                ,ack_th(N_,M_,P)
                ,E =.. [ack,N_,M_,P]
                ,(   Ex == true
                 ->   encapsulated_clauses([E],[E_])
                 ;   E_ = E
                 )
                )
               ,Es).



                /*******************************
                *   THEORIES AND HYPOTHESES    *
                *******************************/


% Learned with N = 1, M = 2.
/*
ack(A,A,B):-p(A,C),p(A,C),ack(A,C,D),ack(C,D,B).
ack(A,B,C):-zero(A),p(C,B).
ack(A,B,C):-p(A,B),zero(B),one(A),ack(B,A,C).
ack(A,B,C):-p(A,D),p(B,A),ack(A,A,E),ack(D,E,C).
*/

% Learned with N = 2, M = 3.
/*
ack(A,A,B):-p(A,C),p(A,C),ack(A,C,D),ack(C,D,B).
ack(A,B,C):-zero(A),p(C,B).
ack(A,B,C):-p(A,B),zero(B),one(A),ack(B,A,C).
ack(A,B,C):-p(A,B),p(B,D),ack(A,D,E),ack(B,E,C).
ack(A,B,C):-p(A,D),zero(B),one(D),ack(D,D,C).
ack(A,B,C):-p(A,D),p(B,A),ack(A,A,E),ack(D,E,C).
ack(A,B,C):-p(A,D),p(B,E),ack(A,E,F),ack(D,F,C).
*/

% Target theory.
ack_th(0,N,s(N)).
ack_th(s(M),0,P):- ack_th(M,s(0),P).
ack_th(s(M),s(N),P):- ack_th(s(M),N,S), ack_th(M,S,P).

% Targe theory with flattening:
/*
ack_flat(Z,N,M):- zero(Z), p(M,N).
ack_flat(M,Z,P):- p(M,N), zero(Z), one(O), ack_flat(N,O,P).
ack_flat(M,N,P):- p(M,M_), p(N,N_), ack_flat(M,N_,S), ack_flat(M_,S,P).
*/

/* Learned by Louise:
?- time(learn(ack/3)).
ack(A,B,C):-p(A,D),p(B,E),ack(A,E,F),ack(D,F,C).
ack(A,B,C):-zero(A),p(C,B).
ack(A,B,C):-p(A,D),zero(B),one(E),ack(D,E,C).
% 42,774 inferences, 0.000 CPU in 0.009 seconds (0% CPU, Infinite Lips)
true.
*/


                /*******************************
                *       PEANO ARITHMETIC       *
                *******************************/


%!      zero(?Zero) is semidet.
%
%       The number Zero.
%
zero(0).


%!      one(?One) is semidet.
%
%       The number One in Peano notation.
%
one(s(0)).


%!      p(?N,?S) is nondet.
%
%       Peano successor relation.
%
p(s(0),0).
p(s(s(N)),s(N)):-
        p(s(N),N).


%!      peano(?Digit,?Peano) is nondet.
%
%       Convert between a Digit and a Peano number.
%
%       Use this program to quickly convert between Peano notation and
%       arabic notation for easy testing of a learned theory.
%
%       Accepted modes are (+,-) and (-,+). In mode (?,?) this predicate
%       returnsonly 0 deterministically.
%
%       Examples:
%       ==
%       ?- ackermann:peano(1,P).
%       P = s(0).
%
%       ?- ackermann:peano(I,s(0)).
%       I = 1.
%
%       ?- ackermann:peano(N,P).
%       N = P, P = 0.
%       ==
%
peano(N,P):-
        peano(P,0,N).

peano(0,N,N):-
        !.
peano(s(P),N,Acc):-
        succ(N,N_)
        ,peano(P,N_,Acc).
