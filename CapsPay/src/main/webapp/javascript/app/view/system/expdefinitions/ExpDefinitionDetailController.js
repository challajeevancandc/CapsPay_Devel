/**
* view controller of system's ExpDefinition view
* @author svangara
*/

Ext.define('CapsPay.view.system.expdefinitions.ExpDefinitionDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.expdefinitionviewctrl',
    onExpDefinitionSelect:function(view,selectedRecord,item,index,event){
    	if(selectedRecord !=undefined){
    		//Getting the form Object
    		var expDefinitionForm=this.lookupReference('expdefinitionform');
    		expDefinitionForm.loadRecord(selectedRecord);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(expDefinitionForm);
    	}
    }
});
