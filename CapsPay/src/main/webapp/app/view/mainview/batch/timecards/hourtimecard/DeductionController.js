/**
 * Timecard deduction view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.DeductionController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-deduction-viewctrl',
	requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow'],
	parentViewController : null,
	timecardHeaderId : null,
	onClearBtnClick : function(btn) {
		alert('onClearBtnClick');
	},
	onSaveBtnClick : function(btn) {
		alert('onSaveBtnClick');
	},
	onDeleteBtnClick : function(btn) {
		alert('onDeleteBtnClick');
	},
	onRefreshListBtnClick : function(btn) {
		alert('onRefreshListBtnClick');
	},
	onCloseBtnClick : function(btn) {
		alert('onCloseBtnClick');
	},
	getDeductionList : function(timecardHeaderId) {
		var me = this;
		if(timecardHeaderId != null && timecardHeaderId >= 0) {
			var deductionListStore = me.getStore('timecardDeductionList');
			deductionListStore.getProxy().setExtraParams({
				'timecardHeaderId' : timecardHeaderId
			});
			
			deductionListStore.load();
		}
		
	},
	onFindVendorBtnClick : function(btn) {
		alert('onFindVendorBtnClick');
		//open vendor name search window
		var me = this ;
		var vendorSearchWindow = Ext.create('CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow');
    	var vendorSearchViewController = vendorSearchWindow.getController();
		if(me.lookupReference('txtVendorNumber').getValue()){
			if(me.lookupReference('txtVendorNumber').getValue().trim() != '') {
				vendorSearchViewController.lookupReference('txtVendorNumber').setValue(me.lookupReference('txtVendorNumber').getValue());
				var vendorSearchStore = vendorSearchViewController.getStore('vendorSearchList');
				vendorSearchStore.getProxy().setExtraParams({
					'eorId' : sessionStorage.getItem("tc_eorId"),
					'vendorNumber' : me.lookupReference('txtVendorNumber').getValue().trim()
				});
				vendorSearchStore.load(function(records,operation,success) {
					if(success){
						if(vendorSearchStore.getCount() == 0){
							Helper.showMessage('Error','No Vendors found for this criteria.',null,Ext.MessageBox.ERROR);
						}
					}
				});
			}
		}
    	// pass parent controller to pop up window
		vendorSearchViewController.parentViewController = me;
	}
});