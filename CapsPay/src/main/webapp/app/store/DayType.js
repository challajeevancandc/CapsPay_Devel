Ext.define('CapsPay.store.DayType', {
    extend: 'Ext.data.Store',

    alias: 'store.daytype',

    fields: [
        'id', 'value'
    ],

    data: { items: [
			{
				"id" : "1",
				"value" : "Hour"
			}, {
				"id" : "2",
				"value" : "Day"
			}, {
				"id" : "3",
				"value" : "Day/2"
			}, {
				"id" : "4",
				"value" : "Day/4"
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
