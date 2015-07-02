/**
* view controller of system's location view
* @author kshahu
*/

Ext.define('CapsPay.view.system.location.LocationDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
//    mixins:['CapsPay.util.CommonToolbarFn'],
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.locationviewctrl'
//    	,
//    onLocationSelect:function(view,selectedRecord,item,index,event){
//    	if(selectedRecord != undefined){
//    		//Getting the form Object
//    		var locationForm=this.lookupReference('locationform');
//    		locationForm.loadRecord(selectedRecord);
//    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
//    		this.enableButtonsOnRecordSelection(locationForm);
//    	}
//    }
});
