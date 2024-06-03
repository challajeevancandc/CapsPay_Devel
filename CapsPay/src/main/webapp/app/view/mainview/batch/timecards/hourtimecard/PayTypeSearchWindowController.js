/**
 * Pay Type Search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-paytypesearch-viewctrl',
	hourcardController : null,
	isEnableFringes : false,
	batchDefaultsController : null,
	fieldRef : null,

	onPayTypeSelect : function(cmb, record, eOpts) {
		var me = this;
		me.lookupReference('payTypeTextField').reset();
	},

	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.onSubmitBtnClick();
		}
	},

	onSubmitBtnClick : function() {
		var me = this;
		var payTypeSearchStore = me.getStore('payTypeSearchList');
		if (me.lookupReference('payTypeTextField').getValue().trim() != "") {
			if(me.batchDefaultsController != null){
				payTypeSearchStore.getProxy().setExtraParams({
					'searchByColumn' : me.lookupReference('payTypeSearchCombo').getValue(),
					'searchByValue' : me.lookupReference('payTypeTextField').getValue().trim(),
					'isFringeable' : 2
				});
				me.fieldRef = me.batchDefaultsController.fieldRef.substring(1);
				me.batchDefaultsController.lookupReference('payTypeTxtField'.concat(me.fieldRef)).setValue(me.lookupReference('payTypeTextField').getValue().trim());
				me.batchDefaultsController.getPayTypeDetailByPayType(me.fieldRef );
			}else{
				me.hourcardController.lookupReference('payTypeTxtField').setValue(me.lookupReference('payTypeTextField').getValue().trim());
				me.hourcardController.getPayTypeDetailByPayType();
				payTypeSearchStore.getProxy().setExtraParams({
					'searchByColumn' : me.lookupReference('payTypeSearchCombo').getValue(),
					'searchByValue' : me.lookupReference('payTypeTextField').getValue().trim(),
					'isFringeable' : (sessionStorage.getItem("tc_forceNoFringeCalculation") == 1 ? null : (me.isEnableFringes ? 0 : 1))
				});
			}
			payTypeSearchStore.load(function(records, operation, success) {
				if (success) {
					if (payTypeSearchStore.getCount() == 0) {
						Helper.showMessage('Error', 'This Pay Type cannot be found or is an Employee Fringe Type. Please enter a valid Pay Type.', null, Ext.MessageBox.ERROR);
					}
				}
			});
		}
	},
	onPayTypeRecordSelect : function(view, record, item, index, e, eOpts) {
		var me = this;
		if (record != undefined) {
			if(me.hourcardController != null){
				me.hourcardController.lookupReference('payTypeIdTxtField').setValue(record.get('payTypeId'));
				me.hourcardController.lookupReference('payTypeTxtField').setValue(record.get('payType'));
				me.hourcardController.lookupReference('payTypeDescription').setValue(record.get('description'));
				me.hourcardController.lookupReference('formPayTypeCodeDescription').setValue(record.get('payType') + ' - ' + record.get('description'));
			}else if(me.batchDefaultsController != null){
				me.batchDefaultsController.lookupReference('payTypeIdTxtField'.concat(me.fieldRef)).setValue(record.get('payTypeId'));
				me.batchDefaultsController.lookupReference('payTypeTxtField'.concat(me.fieldRef)).setValue(record.get('payType'));
				me.batchDefaultsController.lookupReference('payTypeDescription'.concat(me.fieldRef)).setValue(record.get('description'));}
			// close the window
			me.getView().destroy();
		}
	}
});