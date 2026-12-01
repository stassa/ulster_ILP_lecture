:-module(enc_path, [m/3]).

/** <module> Encapsulated path program for Vanilline

*/

                /*******************************
                *     ENCAPSULATED PROGRAM     *
                *******************************/

m(edge,a,b).
m(edge,a,c).
m(edge,c,d).
m(edge,d,e).
m(edge,e,f).
m(edge,c,f).

%m(path,X,Y):- m(edge,X,Y).
%m(path,X,Y):- m(edge,X,Z), m(path,Z,Y).


                /*******************************
                *          METARULES           *
                *******************************/


% P(x,y) <- Q(x,y)               "Identity" metarule (reflexivity)
m(_P,X,Y):- m(_Q,X,Y).
%
% P(x,Y) <- Q(x,z), P(z,y)       "Tailrec" metarule (tail recursion)
m(P,X,Y):- m(_Q,X,Z), m(P,Z,Y).
