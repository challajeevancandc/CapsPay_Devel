/**
 * Calculation Warnings window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.timecard.ClientValidationWindow', {
	extend : 'Ext.window.Window',
	requires : ['Ext.window.Window'],
	modal : true,
	floating: true,
	autoShow : true,
	width : 600,
	height : 500,
	closable : true,
	buttonAlign : 'center',
	title : 'Calculation Warnings',
	layout : {
		type : 'fit'
	},
	initComponent : function() {
		var me = this;
		me.callParent(arguments);
		/*me.mon(Ext.getBody(), 'click', function(el, e) {
			me.close(me.closeAction);
		}, me, {
			delegate : '.x-mask'
		});*/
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