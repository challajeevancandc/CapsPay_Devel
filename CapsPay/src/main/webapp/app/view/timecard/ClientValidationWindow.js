/**
 * Calculation Warnings window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.timecard.ClientValidationWindow', {
	extend : 'Ext.window.Window',
	requires : ['Ext.window.Window'],
	modal : true,
	autoShow : true,
	width : 600,
	height : 500,
	closable : true,
	buttonAlign : 'center',
	title : 'Calculation Warnings',
	layout : {
		type : 'fit'
	},
	items : [{
		xtype : 'customtextarea',
		itemId : 'clientValidationWindowId',
		readOnly : true
	}],
	buttons : [{
		text : 'Ok',
		handler : function() {
			var me = this;
			me.up('window').destroy();
		}
	}]
});