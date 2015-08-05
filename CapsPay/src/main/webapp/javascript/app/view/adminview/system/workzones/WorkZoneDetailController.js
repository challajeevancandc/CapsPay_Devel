/**
 * view controller of system's Work Zone view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workzones.WorkZoneDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFunction'],
    alias: 'controller.system-workzone-viewctrl',
    onContractTypeSelect:function(cmb,rec,eOpts){
    	var store=this.getStore('systemWcTypeList');    	
    	//reload systemWcTypeList store records based upon contract type selection
    	Helper.getStoreRecordsBasedUponId(store,cmb);
	 	
    }
	
});
