/**
* view controller of system's SystemPrinter view
* @author svangara
*/

Ext.define('CapsPay.view.system.systemprinters.SystemPrinterDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.systemprinterviewctrl',
    onSystemPrinterSelect:function(view,selectedRecord,item,index,event){
    	if(selectedRecord !=undefined){
    		//Getting the form Object
    		var systemPrinterForm=this.lookupReference('systemprinterform');
    		systemPrinterForm.loadRecord(selectedRecord);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(systemPrinterForm);
    	}
    },
    
    setDefaultOffice:function(store,records,success){
		//setting the Office COMBO default value
    	//debugger;
    	var me=this;
    	me.lookupReference('officeListComb').setValue(store.first().data.id);
    	
	}
});
