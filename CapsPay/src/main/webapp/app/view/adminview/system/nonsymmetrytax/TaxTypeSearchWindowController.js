/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.system-nonsymmetrytax-taxtypesearch-viewctrl',
	parentViewController : null,
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			var txtcurrentTaxType = me.lookupReference('txtcurrentTaxType').getValue();
			if (txtcurrentTaxType == 1) {
//				me.parentViewController.lookupReference('nonSymmetryTaxForm').loadRecord(selectedRecord);
				me.parentViewController.lookupReference('currentTaxTypeId').setValue(selectedRecord.get('taxTypeId'));
				me.parentViewController.lookupReference('taxTypeCombo').setRawValue(selectedRecord.get('description'));
			} else if (txtcurrentTaxType == 2) {
//				me.parentViewController.lookupReference('nonSymmetryTaxForm').loadRecord(selectedRecord);
				me.parentViewController.lookupReference('currentTaxTypeToReplaceId').setValue(selectedRecord.get('taxTypeId'));
				me.parentViewController.lookupReference('taxTypeReplaceCombo').setRawValue(selectedRecord.get('description'));
			}
			// close the window
			me.getView().destroy();
		}
	},
	onEnterClick : function(button, e, options) {
    	if(e.getKey() == e.ENTER) { 
    		this.onTaxTypeSearchBtnClick(button, e, options);
    	}
    },
	onTaxTypeSearchBtnClick : function(button, e, options) {
		var me = this;
		var taxTypeFieldCmb = me.lookupReference('taxTypeSearchableFieldCmb').getValue();
		var txtTaxTypeSearch = me.lookupReference('txtTaxTypeSearch');
		var isFederalCmb = me.lookupReference('isFederalCmb').getValue() ? 1 : 0;
		var isEmployerCmb = me.lookupReference('isEmployerCmb').getValue() ? 1 : 0;
		var stateTaxFieldCmb = me.lookupReference('stateTaxFieldCmb');
		var isStateCmb = me.lookupReference('isStateCmb').getValue() ? 1 : 0;
		var isLocalCmb = me.lookupReference('isLocalCmb').getValue() ? 1 : 0;
		var excludeBillingCmb = me.lookupReference('excludeBillingCmb').getValue() ? 1 : 0;
		var excludeEorCmb = me.lookupReference('excludeEorCmb').getValue() ? 1 : 0;
		
		var taxTypeSearchStore = me.getStore('taxTypeSearchList');
		
		if (me.validateParams()) {
		if (txtTaxTypeSearch) {
			taxTypeSearchStore.getProxy().setExtraParams({
					'paramType' : taxTypeFieldCmb,
					'paramValue' : txtTaxTypeSearch.getValue(),
					'isFederal' : isFederalCmb,
					'isEmployer' : isEmployerCmb,
					'state' : stateTaxFieldCmb.getValue(),
					'isState' : isStateCmb,
					'isLocal' : isLocalCmb,
					'excludeBilling' : excludeBillingCmb,
					'excludeEor' : excludeEorCmb
				});
			taxTypeSearchStore.load(function(records,operation,success){
				if (success) {
					if (taxTypeSearchStore.getCount() == 0) {
						Helper.showMessage('Error','This Tax Type cannot be found. Please enter a valid Tax Type.',null,Ext.MessageBox.ERROR);
						txtTaxTypeSearch.focus();
					}
				}
			});
		}
		}
	},
	validateParams : function() {
		var me = this;
		var stateTaxFieldCmb = me.lookupReference('stateTaxFieldCmb');
		var isStateCmb = me.lookupReference('isStateCmb').getValue() ? 1 : 0;
		var isLocalCmb = me.lookupReference('isLocalCmb').getValue() ? 1 : 0;
		if (isStateCmb == 1 && stateTaxFieldCmb.getValue() == null) {
//			Helper.showMessage('Error','If State Taxes is selected a State is required.',null,Ext.MessageBox.ERROR);
			stateTaxFieldCmb.focus();
			return false;
		}
		if (isLocalCmb == 1 && stateTaxFieldCmb.getValue() == null) {
//			Ext.Msg.alert('Error', 'If Local Taxes is selected a State is required.');
//			Helper.showMessage('Error','If Local Taxes is selected a State is required.',null,Ext.MessageBox.ERROR);
			stateTaxFieldCmb.focus();
			return false;
		}
		return true;
	}
});
