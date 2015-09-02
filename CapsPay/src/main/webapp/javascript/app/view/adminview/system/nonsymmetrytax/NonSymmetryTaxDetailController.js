/**
* view controller of system's NonSymTax view
* @author svangara
*/

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.NonSymmetryTaxDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-nonsymmetrytax-viewctrl',
    requires : ['CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindow'],
    onFindTaxTypeBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindow');
    },
    
    onSaveBtnClick : function(btn) {
    	var me = this;
    	var cmbTaxType = me.lookupReference('cmbTaxType').getValue();
    	var cmbTaxTypeReplace = me.lookupReference('cmbTaxTypeReplace').getValue();
    	var nfTaxRate = me.lookupReference('nfTaxRate').getValue();
    	var dtEffectiveDate = me.lookupReference('dtEffectiveDate').getValue();
    	
    	if(cmbTaxType==null || cmbTaxType.isEmpty()) {
    		Ext.Msg.alert('Non Symmetry Tax Error', 'A valid Tax Type must be selected.');
    		cmbTaxType.focus();
    	}
    	else if((nfTaxRate==null || nfTaxRate==0)
				&& (cmbTaxTypeReplace==null || cmbTaxTypeReplace.isEmpty()) ) {
    		Ext.Msg.alert('Non Symmetry Tax Error', 'Tax Rate cannot be 0 or blank if Tax Type To Replace is not selected.');
    		nfTaxRate.focus();
    	}
    	else if(dtEffectiveDate==null || dtEffectiveDate.isEmpty()) {
    		Ext.Msg.alert('Non Symmetry Tax Error', 'Effective Date cannot be blank.');
    		dtEffectiveDate.focus();
    	}
    }
});
