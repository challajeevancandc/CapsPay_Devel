/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.VendorSearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-eoremployee-vendorsearch-viewctrl',
	parentViewController : null,
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		var tab = me.parentViewController.lookupReference('eorEmployeeTabPanel');
		var refVendorName = null;
		var refVendorId = null;
		var refVendorNumber = null;
		
		if (tab.getActiveTab().getReference() == 'deductionsTab') {
			refVendorName = 'txtVendorName';
			refVendorId = 'txtVendorId';
			refVendorNumber = 'txtVendorNumber';
		} else if (tab.getActiveTab().getReference() == 'eorEmployeeTrustFund') {
			if (me.lookupReference('txtVendor2').getValue() == 2) {
				refVendorName = 'vendor2NameMTF';
				refVendorId = 'vendor2IdMTF';
				refVendorNumber = 'vendor2NumberMTF';
			} else {
				refVendorName = 'vendorNameMTF';
				refVendorId = 'vendorIdMTF';
				refVendorNumber = 'vendorNumberMTF';
			}
		} else if (tab.getActiveTab().getReference() == 'garnishmentsTab') {
			var garnishType = me.parentViewController.lookupReference('garnishmentTypeCombo').getRawValue();
			if (garnishType == 'IRS_LEVY') {
				refVendorName = 'irsVendorName';
				refVendorId = 'irsVendorId';
				refVendorNumber = 'irsVendorNumber';
			} else if (garnishType == 'CHILD_SUPPORT') {
				refVendorName = 'childVendorName';
				refVendorId = 'childVendorId';
				refVendorNumber = 'childVendorNumber';
			} else if (garnishType == 'BANKRUPTCY') {
				refVendorName = 'bankruptcyVendorName';
				refVendorId = 'bankruptcyVendorId';
				refVendorNumber = 'bankruptcyVendorNumber';
			} else if (garnishType == 'STATE') {
				refVendorName = 'stateVendorName';
				refVendorId = 'stateVendorId';
				refVendorNumber = 'stateVendorNumber';
			} else if (garnishType == 'OTHER' || garnishType == 'OTHER_IRS' || garnishType == 'OTHER_STATE') {
				refVendorName = 'otherVendorName';
				refVendorId = 'otherVendorId';
				refVendorNumber = 'otherVendorNumber';
			} else if (garnishType == 'CREDIT') {
				refVendorName = 'creditVendorName';
				refVendorId = 'creditVendorId';
				refVendorNumber = 'creditVendorNumber';
			} else if (garnishType == 'SPOUSAL_SUPPORT') {
				refVendorName = 'spousalVendorName';
				refVendorId = 'spousalVendorId';
				refVendorNumber = 'spousalVendorNumber';
			}
		}
		
		if (selectedRecord != undefined) {
			me.parentViewController.lookupReference(refVendorNumber).setValue(selectedRecord.get('vendorNumber'));
			me.parentViewController.lookupReference(refVendorName).setValue(selectedRecord.get('vendorName'));
			me.parentViewController.lookupReference(refVendorId).setValue(selectedRecord.get('vendorId'));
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
