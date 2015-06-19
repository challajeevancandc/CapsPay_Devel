/**
* view controller of system's hire location view
*/

Ext.define('CapsPay.view.system.hirelocation.HireLocationDetailController', {
    extend: 'Ext.app.ViewController',
  /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.hirelocationviewctrl',
    onHireLocationSelect:function(view,selectedRecord,item,index,event){
    	if(selectedRecord != undefined){
    		//Getting the form Object
    		var hireLocationForm=this.lookupReference('hirelocationform');
    		hireLocationForm.loadRecord(selectedRecord);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(hireLocationForm);
    	}
    }
});
