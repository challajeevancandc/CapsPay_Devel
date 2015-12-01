/**
* view controller of Projects view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.client.projects.ProjectsController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.client-projects-viewctrl',
    requires : ['CapsPay.view.mainview.client.projects.SignatorySearchWin'],
    
    onFindSignatoryBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.mainview.client.projects.SignatorySearchWin');
    },
    
    initViewModel:function(viewModel){
		var store = viewModel.getStore('projectsList');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		if(clientCmb.getValue()){
			store.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			store.load();
		}
		
	}
});
