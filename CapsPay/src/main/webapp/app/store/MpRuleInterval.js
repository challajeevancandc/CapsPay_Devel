Ext.define('CapsPay.store.MpRuleInterval', {
	extend : 'Ext.data.Store',

	alias : 'store.mpRuleInterval',

	fields : ['code', 'value'],

	data : {
		items : [{
			"code" : "F",
			"value" : "F"
		}, {
			"code" : "PR",
			"value" : "PR"
		}, {
			"code" : "PR+F",
			"value" : "PR+F"
		}, {
			"code" : "PR2X",
			"value" : "PR2X"
		}, {
			"code" : "PR3X",
			"value" : "PR3X"
		}, {
			"code" : "PR3XP",
			"value" : "PR3XP"
		}, {
			"code" : "PAY1X",
			"value" : "PAY1X"
		}, {
			"code" : "PAY15",
			"value" : "PAY15"
		}, {
			"code" : "PAY2X",
			"value" : "PAY2X"
		}, {
			"code" : "PAY3X",
			"value" : "PAY3X"
		}, {
			"code" : "1XPREM",
			"value" : "1XPREM"
		}]
	},

	proxy : {
		type : 'memory',
		reader : {
			type : 'json',
			rootProperty : 'items'
		}
	}
});
