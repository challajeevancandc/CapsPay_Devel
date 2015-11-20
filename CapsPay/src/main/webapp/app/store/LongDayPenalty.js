Ext.define('CapsPay.store.LongDayPenalty', {
    extend: 'Ext.data.Store',

    alias: 'store.longDayPenalty',

    fields: [
        'id', 'value'
    ],

    data: { items: [
			{
				"id" : "1",
				"value" : "1X"
			}, {
				"id" : "2",
				"value" : "2X"
			}, {
				"id" : "3",
				"value" : "3X"
			}, {
				"id" : "4",
				"value" : "PR"
			}, {
				"id" : "5",
				"value" : "MC"
			}, {
				"id" : "6",
				"value" : "GUAR"
			}, {
				"id" : "7",
				"value" : "None"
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
