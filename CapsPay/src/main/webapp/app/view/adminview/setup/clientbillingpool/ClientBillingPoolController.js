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
	subscribedClients : [],
	unsubscribedClients : [],
	
	initViewModel:function(viewModel){
		var store = viewModel.getStore('setupClientBillingPoolList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientStore = this.lookupReference('billingPoolClientItemSelectorField');
		if(eorCmb){
			store.getProxy().setExtraParams({'eorId' : eorCmb.getValue()});
			store.load();
		}
//		if(eorCmb){
//			clientStore.getStore().getProxy().setExtraParams({
//				'eorId' : eorCmb.getValue(),
//				'clientBillingPoolId' : 1
//			});
//			clientStore.getStore().load();
//		}
		
	},
	
	onSubscribedBtnClick : function(btn){
		var unsubscribedClientListGrid = this.lookupReference('unsubscribedClientListGrid');
		var subscribedClientListGrid = this.lookupReference('subscribedClientListGrid');
		var selectedClients  = unsubscribedClientListGrid.getSelectionModel().getSelection();
		for (var i = 0; i < selectedClients.length; i++) {
			unsubscribedClientListGrid.getStore().remove(selectedClients[i]);
			subscribedClientListGrid.getStore().add(selectedClients[i]);
			subscribedClientListGrid.getStore().sort('clientName','ASC');
		}
		
		/*var unsubscribedClientListGrid = this.lookupReference('unsubscribedClientListGrid');
		var subscribedClientListGrid = this.lookupReference('subscribedClientListGrid');
		var selectedClients  = unsubscribedClientListGrid.getSelectionModel().getSelection();
		for (var i = 0; i < selectedClients.length; i++) {
			unsubscribedClientListGrid.getStore().remove(selectedClients[i]);
			subscribedClientListGrid.getStore().add(selectedClients[i]);
		}*/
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
			unsubscribedClientListGrid.getStore().sort('clientName','ASC');
		}
		/*for (var i = 0; i < selectedClients.length; i++) {
			var selectedClient = subscribedClientListGrid.getSelectionModel().getSelection()[i].data;
			if(selectedClient.clientId !== currentClientId){
				this.unsubscribedClients.push({clientId : selectedClient.clientId,clientName : selectedClient.clientName });
			}
		}*/
	},
	
	/*checkRecordExistInListOrNot : function(currentClientId,clientList){
		for(var i=0 ;i<clientList.length;i++){
			if(clientList[i].clientId !== currentClientId){
				clientList.push({clientId : clientList[i].clientId,clientName : clientList[i].clientName });
			}
		}
	},*/
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		//Helper.showProgressWin('Loading...','Please wait...');
		var me = this;
		if (selectedRecord != undefined) {
			//Getting the current form object
			this.currentForm = this.lookupReference('clientBillingPoolForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			
			/*//load unsubscribed client list 
			var serviceStore = Helper.getReadOperationStore('clientBillingPoolController/getSubscribedAndUnsubscribedClientList',{
				'clientBillingPoolId' : selectedRecord.get('clientBillingPoolId'),
				'eorId' : selectedRecord.get('eorId'),
				'isSubscribed' : false
			});
			//serviceStore.getProxy().getReader().type = 'array';
			serviceStore.load(function(store, records, success) {
				if(success){
					var subscribedClientList = [];
					var unsubscribedClientList = [];
					//me.lookupReference('itemselector-field').setValue();
					//me.lookupReference('itemselector-field').setValue(['1','2']);
				}
			});*/
			
			var serviceDetailStore = Helper.getStoreObject('clientBillingPoolController/getSubscribedAndUnsubscribedClientList','CapsPay.model.setup.ClientBillingPool',
					    {
							'clientBillingPoolId' : selectedRecord.get('clientBillingPoolId'),
							'eorId' : selectedRecord.get('eorId')
						},
					false);
			serviceDetailStore.load(function(records, operation,success) {
				if (success) {
					Ext.MessageBox.hide();
					if(records.length > 0){
						var subscribedClientList = records[0].get('subscribedClientIds');
						var unsubscribedClientList = records[0].get('unsubscribedClientList');
						//me.lookupReference('itemSelectorField').getStore().loadData(unsubscribedClientList);
						//me.lookupReference('itemSelectorField').setValue(subscribedClientList);
						//me.lookupReference('itemselector-field').setValue(['1','2']);
					}
				}
			});
			
			
			
			/*//load unsubscribed client list
			var unsubscribedClientStore = this.getStore('unsubscribedClientList');
			unsubscribedClientStore.getProxy().setExtraParams({
				'clientBillingPoolId' : selectedRecord.get('clientBillingPoolId'),
				'eorId' : selectedRecord.get('eorId'),
				'isSubscribed' : false
			});
			unsubscribedClientStore.load();
			
			//load subscribed client list
			var subscribedClientStore = this.getStore('subscribedClientList');
			subscribedClientStore.getProxy().setExtraParams({
				'clientBillingPoolId' : selectedRecord.get('clientBillingPoolId'),
				'eorId' : selectedRecord.get('eorId'),
				'isSubscribed' : true
			});
			subscribedClientStore.load();*/
		}
	},
	
	onSaveBtnClick : function(){
		this.currentForm = this.lookupReference('clientBillingPoolForm');
		this.currentGrid = this.lookupReference('clientBillingPoolGrid');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.eorId = eorCmb.getValue();
		formFieldValues.deleted = 0;
		// add login user id
		formFieldValues.updateUser = Helper.getLoginUserId();
			
		formFieldValues.subscribedClientIds = this.lookupReference('itemSelectorField').getValue();
		/*var subscribedClientListGridStore = this.lookupReference('subscribedClientListGrid').getStore();
		var subscribedClientIds = [];
		if(subscribedClientListGridStore.getCount() > 0){
			for(var i = 0 ;i < subscribedClientListGridStore.getCount(); i++){
				subscribedClientIds.push(subscribedClientListGridStore.getData().items[i].get('clientId'));
			}
		}*/
		
		//formFieldValues.subscribedClientIds = subscribedClientIds;
		/*var requestData = {
				'clientBillingPoolDto' : formFieldValues,
				'subscribedClientIds' : subscribedClientIds
		}*/
		
		// update the record
		if (formFieldValues.clientBillingPoolId != null && formFieldValues.clientBillingPoolId != '') {
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
		}
		
		
	},
	
	saveFormDetails : function(currentGrid, currentForm, formFieldValues, isUpdate, isGridListRefresh) {
		//formFieldValues.deleted = 0;
		if (!currentForm.isValid()) {
			return;
		}
		if (isUpdate) {
			//Showing the progress bar
			this.showProgressWindow('Updating, please wait...', 'Updating...');
		} else {
			//Showing the progress bar
			this.showProgressWindow('Saving, please wait...', 'Saving...');
		}
		//code to save record(create/update operation)
		this.submitFormDetails(Helper.CREATE_OPERATION, currentGrid, currentForm, formFieldValues, isGridListRefresh);
	},
	
	/*function is called to save/delete/update/duplicate the form */
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		var me = this;
		//Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(120000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout: 120000, //120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try { 
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						//me.showPageSpecificMessageBasedUponUpdateCount(record);
						if(me.showPageSpecificMessageBasedUponUpdateCount(record)){
							if(currentGrid.modelName != undefined ){
								if(isGridListRefresh == null || !isGridListRefresh){
									var modelObj = Ext.create(currentGrid.modelName);
									// copy all record data to model object
									Ext.apply(modelObj.data,record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									me.updateStoreRecord(operation, record, currentGrid, currentForm,uniqueFieldNameToSearch,uniqueValueToSearch);
								}
								else {
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid,	currentForm);
									//me.lookupReference(me.getView().gridReference).reload();
								}
							}
							else{
								//Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
					  }
					}
				} catch (ex) {
					//Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	}

});
