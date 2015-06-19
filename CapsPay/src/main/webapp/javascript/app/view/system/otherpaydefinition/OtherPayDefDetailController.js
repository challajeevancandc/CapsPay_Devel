/**
* view controller of system's Other Pay Definition view
* @author svangara
*/

Ext.define('CapsPay.view.system.otherpaydefinition.OtherPayDefDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.otherpaydefviewctrl',
    onOtherPayDefSelect:function(view,selectedRecord,item,index,event){
    	if(selectedRecord !=undefined){
    		//Getting the form Object
    		var otherPayDefinitionForm=this.lookupReference('otherpaydefform');
    		otherPayDefinitionForm.loadRecord(selectedRecord);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(otherPayDefinitionForm);
    	}
    }
});
