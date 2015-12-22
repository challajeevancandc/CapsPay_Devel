/**
 * Pay Type Search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-paytypesearch-viewctrl',
	hourcardController : null,
	onPayTypeSelect : function(cmb, record, eOpts) {
		var me = this;
		me.lookupReference('payTypeTextField').clearValue();
	},
	onSubmitBtnClick : function() {
		var me = this;
		var payTypeSearchStore = me.getStore('payTypeSearchList');
		payTypeSearchStore.getProxy().setExtraParams({});
		payTypeSearchStore.load();
	},
	onPayTypeRecordSelect : function(view, record, item, index, e, eOpts ) {
		var me = this;
		if (record != undefined) {
			me.hourcardController.lookupReference('payTypeTxtField').setValue(record.get('payType'));
			me.hourcardController.lookupReference('payTypeDescription').setValue(record.get('description'));
			// close the window
			me.getView().destroy();
		}
	}
});