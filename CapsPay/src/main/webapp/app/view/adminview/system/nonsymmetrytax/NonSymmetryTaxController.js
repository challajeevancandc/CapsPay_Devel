/**
* view controller of system's NonSymTax view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-nonsymmetrytax-viewctrl',
    requires : ['CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindow'],
    
    onFindTaxTypeBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindow');
    },
    
    onEorSelect : function(cmb, rec, eOpts) {
    	var eorId = this.lookupReference('cmbEorList');
    	var clientStore = this.lookupReference('clientItemSelectorField');    
    	
		clientStore.getStore().getProxy().setExtraParams({
			'eorId' : eorId.getValue()
		});
		clientStore.getStore().load();
		clientStore.clearFilter();
    },
    
    onSaveBtnClick : function(btn) {    	
    	this.currentForm = this.lookupReference('nonSymmetryTaxForm');
		this.currentGrid = this.lookupReference('nonSymmetryTaxGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.selectedClientId = this.lookupReference('clientItemSelectorField').getValue();
		if(this.currentForm.isValid() && this.isValidContent()) {
			// update the record
			if (formFieldValues.nonSymmetryTaxId != null && formFieldValues.nonSymmetryTaxId != '') { 
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
    },
	
    isValidContent : function(){
    	var me = this;
    	var taxTypeCombo = me.lookupReference('taxTypeCombo').getValue();
    	var taxTypeReplaceCombo = me.lookupReference('taxTypeReplaceCombo').getValue();
    	var taxRateField = me.lookupReference('taxRateField').getValue();
    	var effectiveDateField = me.lookupReference('effectiveDateField').getValue();
    	
    	if(taxTypeCombo == null || taxTypeCombo.isEmpty()) {
    		Ext.Msg.alert('Non Symmetry Tax Error', 'A valid Tax Type must be selected.');
    		taxTypeCombo.focus();
    		return false;
    	}
    	else if((taxRateField == null || taxRateField == 0)
				&& (taxTypeReplaceCombo == null || taxTypeReplaceCombo.isEmpty()) ) {
    		Ext.Msg.alert('Non Symmetry Tax Error', 'Tax Rate can not be 0 or blank if Tax Type To Replace is not selected.');
    		taxRateField.focus();
    		return false;
    	}
    	else if(effectiveDateField == null || effectiveDateField.isEmpty()) {
    		Ext.Msg.alert('Non Symmetry Tax Error', 'Effective Date can not be blank.');
    		effectiveDateField.focus();
    		return false;
    	}
    	
    	return true;
    }
});
