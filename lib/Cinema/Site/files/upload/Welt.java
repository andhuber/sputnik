package maerchenspiel;

public class Welt {

	public static void main(String[] args) {
		Prinzessin p = new Prinzessin(5);
		Monster m = new Monster(0);
		Zauberer z = new Zauberer();
		Drache d = new Drache(0);
		
		z.zaubern();
		
		m.bewegen();
		
		p.printMuenzen();
		p.geldSammeln(3);
		p.printMuenzen();
		p.kaempfen();
		p.karateschlag();
		p.schwimmen();
		p.bewegen();
		
		d.fliegen();
		d.kaempfen();
		d.feuerSpucken();
		d.bewegen();
		d.geldSammeln(5);
		d.printMuenzen();
		
	}

}
