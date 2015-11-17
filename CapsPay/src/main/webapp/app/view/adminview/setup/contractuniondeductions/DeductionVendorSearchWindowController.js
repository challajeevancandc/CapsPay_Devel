/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractuniondeductions.DeductionVendorSearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-contractuniondeductions-deductionvendorsearch-viewctrl',
	parentViewController : null,
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
//			me.parentViewController.lookupReference('contractUnionDeductionForm').loadRecord(selectedRecord);
			me.parentViewController.lookupReference('txtVendorNumber').setValue(selectedRecord.get('vendorNumber'));
			me.parentViewController.lookupReference('txtVendorName').setValue(selectedRecord.get('vendorName'));
			me.parentViewController.lookupReference('txtVendorId').setValue(selectedRecord.get('vendorId'));
			// close the window
			me.getView().destroy();
		}
	},
	onEnterClick : function(button, e, options) {
    	if(e.getKey() == e.ENTER) { 
    		this.onVendorSearchBtnClick(button, e, options);
    	}
    },
	onVendorSearchBtnClick : function(btn) {
		var me = this;
		var vendorCmb = me.lookupReference('vendorSearchableFieldCmb').getValue();
		var txtVendor = me.lookupReference('txtVendorNumber').getValue();
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var vendorSearchStore = me.getStore('vendorSearchList');
		if (vendorCmb == 'vendorNumber') {
			vendorSearchStore.getProxy().setExtraParams({
					'vendorNumber' : txtVendor,
					'eorId' : eorCmb.getValue()
				});
			vendorSearchStore.load(function(records,operation,success){
				if(success){
					if(vendorSearchStore.getCount() == 0){
						Helper.showMessage('Error','No Vendors found for this criteria.',null,Ext.MessageBox.ERROR);
					}
				}
			});
		} else if (vendorCmb == 'vendorName') {
			vendorSearchStore.getProxy().setExtraParams({
				'vendorName' : txtVendor,
				'eorId' : eorCmb.getValue()
			});
			vendorSearchStore.load(function(records,operation,success){
				if(success){
					if(vendorSearchStore.getCount() == 0){
						Helper.showMessage('Error','No Vendors found for this criteria.',null,Ext.MessageBox.ERROR);
					}
				}
			});
		}
	}
});
