Ext.define('CapsPay.store.PayRate', {
    extend: 'Ext.data.Store',

    alias: 'store.payrate',

    fields: [
        'id', 'value'
    ],

    data: { items: [
			{"id":"1","value":"Neg"},
			{"id":"2","value":"Scale"}
    ]},

    proxy: {
        type: 'memory',
        reader: {
            type: 'json',
            rootProperty: 'items'
        }
    }
});
