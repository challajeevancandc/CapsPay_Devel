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
		if (selectedRecord != undefined) {
			var txtcurrentTaxType = this.lookupReference('txtcurrentTaxType').getValue();
			if (txtcurrentTaxType == 1) {
//				this.parentViewController.lookupReference('nonSymmetryTaxForm').loadRecord(selectedRecord);
				this.parentViewController.lookupReference('taxTypeCombo').setValue(selectedRecord.get('taxTypeId'));
				this.parentViewController.lookupReference('taxTypeCombo').setRawValue(selectedRecord.get('description'));
			} else if (txtcurrentTaxType == 2) {
//				this.parentViewController.lookupReference('nonSymmetryTaxForm').loadRecord(selectedRecord);
				this.parentViewController.lookupReference('taxTypeReplaceCombo').setValue(selectedRecord.get('taxTypeId'));
				this.parentViewController.lookupReference('taxTypeReplaceCombo').setRawValue(selectedRecord.get('description'));
			}
			// close the window
			this.getView().destroy();
		}
	},
	onEnterClick : function(button, e, options) {
    	if(e.getKey() == e.ENTER) { 
    		this.onTaxTypeSearchBtnClick(button, e, options);
    	}
    },
	onTaxTypeSearchBtnClick : function(button, e, options) {
		var taxTypeFieldCmb = this.lookupReference('taxTypeSearchableFieldCmb').getValue();
		var txtTaxTypeSearch = this.lookupReference('txtTaxTypeSearch');
		var isFederalCmb = this.lookupReference('isFederalCmb').getValue() ? 1 : 0;
		var isEmployerCmb = this.lookupReference('isEmployerCmb').getValue() ? 1 : 0;
		var stateTaxFieldCmb = this.lookupReference('stateTaxFieldCmb');
		var isStateCmb = this.lookupReference('isStateCmb').getValue() ? 1 : 0;
		var isLocalCmb = this.lookupReference('isLocalCmb').getValue() ? 1 : 0;
		var excludeBillingCmb = this.lookupReference('excludeBillingCmb').getValue() ? 1 : 0;
		var excludeEorCmb = this.lookupReference('excludeEorCmb').getValue() ? 1 : 0;
		
		var taxTypeSearchStore = this.getStore('taxTypeSearchList');
		if (isStateCmb == 1 && stateTaxFieldCmb.getValue() == null) {
//			Helper.showMessage('Error','If State Taxes is selected a State is required.',null,Ext.MessageBox.ERROR);
			stateTaxFieldCmb.focus();
			return false;
		}
		if (isLocalCmb == 1 && stateTaxFieldCmb.getValue() == null) {
//			Helper.showMessage('Error','If Local Taxes is selected a State is required.',null,Ext.MessageBox.ERROR);
			stateTaxFieldCmb.focus();
			return false;
		}
//		if (this.validateParams()) {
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
				if(success){
//					if (isStateCmb == 1 && stateTaxFieldCmb.getValue() == null) {
//						Helper.showMessage('Error','If State Taxes is selected a State is required.',null,Ext.MessageBox.ERROR);
//						stateTaxFieldCmb.focus();
//					} else if (isLocalCmb == 1 && stateTaxFieldCmb.getValue() == null) {
//						Helper.showMessage('Error','If Local Taxes is selected a State is required.',null,Ext.MessageBox.ERROR);
//						stateTaxFieldCmb.focus();
//					}
					if(taxTypeSearchStore.getCount() == 0){
						Helper.showMessage('Error','This Tax Type cannot be found. Please enter a valid Tax Type.',null,Ext.MessageBox.ERROR);
						txtTaxTypeSearch.focus();
					}
				}
			});
		}
//		}
	}
});
