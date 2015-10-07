/**
 * set up Client Billing Pool detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPoolController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-clientbillingpool-viewctrl',
	
	
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	initViewModel:function(viewModel){
		debugger;
		var store = viewModel.getStore('setupClientBillingPoolList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({'eorId' : eorCmb.getValue()});
			store.load();
		}
		
	},
	subscribedClients : [],
	unsubscribedClients : [],
	
	onSubscribedBtnClick : function(btn){
		var unsubscribedClientListGrid = this.lookupReference('unsubscribedClientListGrid');
		var subscribedClientListGrid = this.lookupReference('subscribedClientListGrid');
		var selectedClients  = unsubscribedClientListGrid.getSelectionModel().getSelection();
		for (var i = 0; i < selectedClients.length; i++) {
			unsubscribedClientListGrid.getStore().remove(selectedClients[i]);
			subscribedClientListGrid.getStore().add(selectedClients[i]);
		}
		/*for (var i = 0; i < selectedClients.length; i++) {
			var selectedClient = unsubscribedClientListGrid.getSelectionModel().getSelection()[i].data;
			if(selectedClient.clientId !== currentClientId){
				this.subscribedClients.push({clientId : selectedClient.clientId,clientName : selectedClient.clientName });
			}
		}*/
	},
	onUnsubscribedBtnClick : function(btn){
		var subscribedClientListGrid = this.lookupReference('subscribedClientListGrid');
		var unsubscribedClientListGrid = this.lookupReference('unsubscribedClientListGrid');
		var selectedClients  = subscribedClientListGrid.getSelectionModel().getSelection();
		for (var i = 0; i < selectedClients.length; i++) {
			subscribedClientListGrid.getStore().remove(selectedClients[i]);
			unsubscribedClientListGrid.getStore().add(selectedClients[i]);
		}
		/*for (var i = 0; i < selectedClients.length; i++) {
			var selectedClient = subscribedClientListGrid.getSelectionModel().getSelection()[i].data;
			if(selectedClient.clientId !== currentClientId){
				this.unsubscribedClients.push({clientId : selectedClient.clientId,clientName : selectedClient.clientName });
			}
		}*/
	},
	
	checkRecordExistInListOrNot : function(currentClientId,clientList){
		for(var i=0 ;i<clientList.length;i++){
			if(clientList[i].clientId !== currentClientId){
				clientList.push({clientId : clientList[i].clientId,clientName : clientList[i].clientName });
			}
		}
	},
	
	onSaveBtnClick : function(){
		debugger;
		this.currentForm = this.lookupReference(this.getView().formReference);
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
	/*	this.currentForm = this.lookupReference('clientBillingPoolForm');
		this.currentGrid = this.lookupReference('clientBillingPoolGrid');
		var formFieldValues = this.currentForm.getValues();
		var subscribedClientListGrid = this.lookupReference('subscribedClientListGrid');
		var unsubscribedClientListGrid = this.lookupReference('unsubscribedClientListGrid');
		formFieldValues.subscribedClients = subscribedClientListGrid.getStore().getModifiedRecords();
		formFieldValues.unsubscribedClients = unsubscribedClientListGrid.getStore().getModifiedRecords();*/
		// update the record
		if (formFieldValues.clientBillingPoolId != null && formFieldValues.clientBillingPoolId != '') {
			this.saveFormDetails(this.lookupReference(this.getView().gridReference),
					this.currentForm, formFieldValues, true);
			/*this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);*/
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
	}

});
