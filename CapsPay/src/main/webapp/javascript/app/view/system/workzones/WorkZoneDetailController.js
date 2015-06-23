/**
 * view controller of system's Work Zone view
 * @author svangara
 */

Ext.define('CapsPay.view.system.workzones.WorkZoneDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.workzoneviewctrl',
    
    onWorkZoneSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the form Object
			var workZoneForm = this.lookupReference('workzoneform');
			workZoneForm.loadRecord(selectedRecord);
			//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(workZoneForm);
		}
	},
    onContractTypeSelect:function(cmb,rec,eOpts){
    	var store=this.getStore('systemWcTypeList');    	
    	//reload records based upon id selection
    	Helper.getStoreRecordsBasedUponId(store,cmb);
    	//this.lookupReference('workCompCmb').bindStore(store);
		var selectedContractId=this.lookupReference('ComboContractTypeItemId').getValue();
//		this.lookupReference('relatedContractType').setValue(selectedContractId);
	 	
    }
	
});
