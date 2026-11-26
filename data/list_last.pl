:-module(list_last, [m/3
                    ,m/2
                    ]).

/** <module> Learn a program to find the last element of a list.

Learn a predicate to select the last item from a list.  Based on an
example proposed by Dr Andrew Cropper.

1. Example query:

==
?- _L = 4, _E = m(llast,[a,b,c,d],d), _Sig = [llast/2], prove_super(_E,_L,_Sig).
llast(A,B):-tail(A,C),empty(C),head(A,B).
llast(A,B):-tail(A,C),llast(C,B).
true ;
false.
==

This is indeed a correct program getting the last element of a list.
You can try it by copy/pasting it in this file and testing it with a
few lists:

==
?- _List = [a,b,c,d,e,f,g], list_last:llast(_List,Last).
Last = g ;
false.

?- _List = [a,b,c,d,e,f,g,1,2,3,4,5,6,7,8,9,10], list_last:llast(_List,Last).
Last = 10 ;
false.
==

Note you'll also need the definitions of the background predicates
head/2, tail/2 and empty/1.  They are already asserted into this file,
along with the learned hypothesis above.


2.  Overgeneralisation

If you make some more experiments with longer training examples you'll
see that Vanilline tends to return over-specialised version of the
target theory first before eventually returning the correct one.  For
example:

==
?- _L = 10, _E = m(llast,[a,b,c,d,e,f,h,h,i],i), _Sig = [llast/2], prove_super(_E,_L,_Sig).
llast(A,B):-llast(A,C),empty(C),head(A,B).
llast(A,B):-tail(A,B),empty(B),tail(A,B).
llast(A,B):-tail(A,C),llast(C,B).
true ;
llast(A,B):-tail(A,C),empty(C),head(A,B).
llast(A,B):-tail(A,C),empty(C),llast(A,B).
llast(A,B):-tail(A,C),llast(C,B).
true ;
llast(A,B):-tail(A,C),empty(C),head(A,B).
llast(A,B):-tail(A,C),llast(C,B).
true ;
false.
==

You can test those hypotheses in the usual way.  For example, let's test
the first returned hypothesis.  As before, copy/past it in this file but
this time remember to *table* it otherwise it will go into an infinite
recursion because of the left-recursion in its first clause:

==
:-table(llast/2).

llast(A,B):-llast(A,C),empty(C),head(A,B).
llast(A,B):-tail(A,B),empty(B),tail(A,B).
llast(A,B):-tail(A,C),llast(C,B).
==

Now query that program like this:

==
121 ?- _List = [a,b,c,d,e,f,g], list_last:llast(_List,Last).
Last = [] ;
Last = g ;
Last = f ;
Last = e ;
Last = d ;
Last = c ;
Last = b ;
Last = a.
==

Yep, clearly over-general.

Why does this happen?  This is another effect of Vanilline storing
ground clauses in its accumulator of refutation sequences, as we can
also see in the ackermann.pl example.  I'll leave tracing Vanilline to
understand exactly how that works as an exercise to the reader.  That's
you!

*/

% P(x,y):- Q(x,z), P(z,y) ("Tailrec")
m(P,X,Y):- m(_Q,X,Z),m(P,Z,Y).

%'P(x,y):- Q(x,z),R(z),S(x,y)'.
m(_P,X,Y):- m(_Q,X,Z),m(_R,Z),m(_S,X,Y).

m(head,[H|_],H).
m(tail,[_|T],T).

m(empty,[]).


/* Learned with m(llast,[a,b,c,d],d)

llast(A,B):-tail(A,C),empty(C),head(A,B).
llast(A,B):-tail(A,C),llast(C,B).
*/
/* Learned with m(llast,[a,b,c,d,e,f,h,h,i],i)
:-table(llast/2).

llast(A,B):-llast(A,C),empty(C),head(A,B).
llast(A,B):-tail(A,B),empty(B),tail(A,B).
llast(A,B):-tail(A,C),llast(C,B).
*/

tail([_|T],T).
head([H|_],H).
empty([]).
