struct A {
	int x;
	string etichetta;
};

struct B {
	int x;
	A interno;
};

begin
	A p1;
	A p2;
	B b1;
	B b2;
	int x = 100;

	p1.x = 7;
	p1.etichetta = "alfa";
	p2 = p1;
	p2.x = 12;

	b1.x = 20;
	b1.interno = p2;
	b2 = b1;
	b2.interno.etichetta = "beta";

	begin
		int p1$x = 999;
		print p1$x; print "\n";
	end

	print p1.x; print " "; print p1.etichetta; print "\n";
	print p2.x; print " "; print p2.etichetta; print "\n";
	print b1.interno.x; print " "; print b1.interno.etichetta; print "\n";
	print b2.interno.x; print " "; print b2.interno.etichetta; print "\n";
	print x; print "\n";
end
