Ext.define('CapsPay.store.RestViolationPenaltyPayment', {
    extend: 'Ext.data.Store',

    alias: 'store.restViolationPenaltyPayment',

    fields : [ 'penalty', 'penaltyDesc' ],

    data: { items: [
                    {
						"penalty" : "0.5X",
						"penaltyDesc" : "0.5X - Half Regular Time"
					},
					{
						"penalty" : "1X",
						"penaltyDesc" : "1X - Regular Time"
					},
					{
						"penalty" : "1.5X",
						"penaltyDesc" : "1.5X - Time and a Half"
					},
					{
						"penalty" : "2X",
						"penaltyDesc" : "2X - Double Time"
					},
					{
						"penalty" : "2.5X",
						"penaltyDesc" : "2.5X - Two and a Half"
					},
					{
						"penalty" : "3X",
						"penaltyDesc" : "3X - Triple Time"
					},
					{
						"penalty" : "SCALE 3.3X",
						"penaltyDesc" : "3.3X - Hourly Scale Rate"
					},
					{
						"penalty" : "OT 0.3333X",
						"penaltyDesc" : "OT 0.3333X - 1/3 OT Rate"
					},
					{
						"penalty" : "DAY 0.25X",
						"penaltyDesc" : "DAY 0.25X - 1/4 Day's Pay"
					},
					{
						"penalty" : "DAY 0.5X",
						"penaltyDesc" : "DAY 0.5X - 1/2 Day's Pay"
					},
					{
						"penalty" : "DAY 1X",
						"penaltyDesc" : "DAY 1X - Day's Pay"
					},
					{
						"penalty" : "NEG 15%",
						"penaltyDesc" : "NEG 15% - 15 percent of Negotiated Rate"
					},
					{
						"penalty" : "MC 15%",
						"penaltyDesc" : "MC 15% - 15 percent of Minimum Call Hours @ Scale Rate"
					},
					{
						"penalty" : "PREM1X",
						"penaltyDesc" : "PREM1X - Regular Time @ Premium Overtime Rate"
					},
					{
						"penalty" : "PREM3X",
						"penaltyDesc" : "PREM3X - Triple Premium (11/10) Time"
					},
					{
						"penalty" : "PREV MULT",
						"penaltyDesc" : "PREV MULT - Use previous Day's Multiplier, but current Day's Rate"
					},
					{
						"penalty" : "PREVMULT-1",
						"penaltyDesc" : "PREVMULT-1 - Use previous Day's Rate and Multiplier - 1X"
					},
					{
						"penalty" : "PREV RATE",
						"penaltyDesc" : "PREV RATE - Use previous Day's Multiplier and Rate"
					},
					{
						"penalty" : "PREV+1x",
						"penaltyDesc" : "PREV+1x - Use previous Day's Multiplier plus 1X and Rate"
					},
					{
						"penalty" : "PREV+1.5x",
						"penaltyDesc" : "PREV+1.5x - Use previous Day's Multiplier plus 1.5X and Rate"
					},
					{
						"penalty" : "PREV+GRID",
						"penaltyDesc" : "PREV+GRID - Use previous Day's Rate and current Day's Multiplier"
					},
					{
						"penalty" : "PREVXGRD+1",
						"penaltyDesc" : "PREVXGRD+1 - Use previous Day's Multiplier times current Day's Multiplier plus 1"
					}
    ]},

    proxy: {
        type: 'memory',
        reader: {
            type: 'json',
            rootProperty: 'items'
        }
    }
});
