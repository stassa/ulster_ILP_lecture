:-module(path, [edge/2
               ,path/2
               ]).


/** <module> An example program for the Vanilline meta-interpreter.

*/

edge(a,b).
edge(a,c).
edge(c,d).
edge(d,e).
edge(e,f).
edge(c,f).

path(X,Y):- edge(X,Y).
path(X,Y):- edge(X,Z), path(Z,Y).

%m(_P,X,Y):- m(_Q,X,Y).
%m(P,X,Y):- m(_Q,X,Z), m(P,Z,Y).
