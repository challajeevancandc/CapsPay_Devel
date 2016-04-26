Ext.define('CapsPay.store.PayCode', {
    extend: 'Ext.data.Store',

    alias: 'store.paycode',

    fields: [
        'payCode', 'payCodeDesc'
    ],

    data: { items: [
			{
				"payCode" : "NONE",
				"payCodeDesc" : "NONE  - No Pay"
			},{
				"payCode" : "GUAR",
				"payCodeDesc" : "GUAR  - Guaranteed Hours using OT Grid (Day 1 - 5)"
			},{
				"payCode" : "GUAR1",
				"payCodeDesc" : "GUAR1 - Guaranteed Hours all at 1X with Negotiated Rate"
			},{
				"payCode" : "GUA1P",
				"payCodeDesc" : "GUA1P - Guaranteed Hours all at 1X with Premium Rate"
			},{
				"payCode" : "MCALL",
				"payCodeDesc" : "MCALL - Minimum Call Hours using OT Grid (Day 1 - 5)"
			},{
				"payCode" : "MCALD",
				"payCodeDesc" : "MCALD - Minimum Call Hours using OT Grid of day"
			},{
				"payCode" : "MC1X",
				"payCodeDesc" : "MC1X  - Minimum Call Hours at 1X with Negotiated Rate"
			},{
				"payCode" : "HALF",
				"payCodeDesc" : "HALF  - Guaranteed Hours using OT Grid (Day 1 - 5) divided by 2 (Half Day)"
			},{
				"payCode" : "FLAT1",
				"payCodeDesc" : "FLAT1 - Entered Hours all at 1X"
			},{
				"payCode" : "FLATD",
				"payCodeDesc" : "FLATD - Entered Hours all at first OT Grid multiplier of day"
			},{
				"payCode" : "FLATG",
				"payCodeDesc" : "FLATG - Entered Hours using OT Grid (Day 1 - 5)"
			},{
				"payCode" : "WORK1",
				"payCodeDesc" : "WORK1 - Actual Hours all at 1X"
			},{
				"payCode" : "WORKD",
				"payCodeDesc" : "WORKD - Actual Hours using OT Grid of day"
			},{
				"payCode" : "WORKG",
				"payCodeDesc" : "WORKG - Actual Hours using OT Grid (Day 1 - 5)"
			},{
				"payCode" : "WG/3",
				"payCodeDesc" : "WG/3  - One Third of Weekly Guarantee"
			},{
				"payCode" : "WG/5",
				"payCodeDesc" : "WG/5  - One Fifth of Weekly Guarantee"
			},{
				"payCode" : "WG/6",
				"payCodeDesc" : "WG/6  - One Sixth of Weekly Guarantee"
			},{
				"payCode" : "WG/56",
				"payCodeDesc" : "WG/56 - One Fifth plus one Sixth of Weekly Guarantee"
			},{
				"payCode" : "WG/12",
				"payCodeDesc" : "WG/12 - One Twelve of Weekly Guarantee"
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
