:-module(path, [edge/2
               ,path/2
               ,m/3
               ]).

edge(a,b).
edge(a,c).
edge(c,d).
edge(d,e).
edge(e,f).
%edge(c,f).

path(X,Y):- edge(X,Y).
path(X,Y):- edge(X,Z), path(Z,Y).

m(edge,a,b).
m(edge,a,c).
m(edge,c,d).
m(edge,d,e).
m(edge,e,f).
%m(edge,c,f).

%m(path,X,Y):- m(edge,X,Y).
%m(path,X,Y):- m(edge,X,Z), m(path,Z,Y).

m(_P,X,Y):- m(_Q,X,Y).
m(P,X,Y):- m(_Q,X,Z), m(P,Z,Y).
