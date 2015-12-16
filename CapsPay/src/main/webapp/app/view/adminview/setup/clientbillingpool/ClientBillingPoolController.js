/**
 * set up Client Billing Pool detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.clientbillingpool.ClientBillingPoolController',
{
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-clientbillingpool-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	subscribedClients : [],
	unsubscribedClients : [],
	
	initViewModel:function(viewModel){
		var store = viewModel.getStore('setupClientBillingPoolList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		if(eorCmb){
			store.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			store.load();
		}		
	},
	
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('clientBillingPoolForm'));
		me.lookupReference('billingPoolClientItemSelectorField').getStore().removeAll();
		me.lookupReference('billingPoolClientItemSelectorField').clearValue();
	},
	
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('clientBillingPoolGrid'), me.lookupReference('clientBillingPoolForm'));
		me.lookupReference('billingPoolClientItemSelectorField').getStore().removeAll();
		me.lookupReference('billingPoolClientItemSelectorField').clearValue();
	},
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		Helper.showProgressWin('Loading...','Please wait...');
		var me = this;
		if (selectedRecord != undefined) {
			//Getting the current form object
			this.clientBillingPoolId = selectedRecord.get('clientBillingPoolId');
			this.currentForm = this.lookupReference('clientBillingPoolForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			//clear itemselector client list
			me.lookupReference('billingPoolClientItemSelectorField').getStore().removeAll();
			me.lookupReference('billingPoolClientItemSelectorField').clearValue();
			
	    	
	    	//Load client unsubscribed list
			var itemSelectorField = this.lookupReference('billingPoolClientItemSelectorField');
			var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			if(eorCmb){
				itemSelectorField.getStore().getProxy().setExtraParams
				({
					'clientBillingPoolId' : selectedRecord.get('clientBillingPoolId'),
					'eorId' : eorCmb.getValue()
				});
				itemSelectorField.getStore().load(function(records,operation,success) {
					if(success){
						//Load client Subscribed list
						var subscribedClientListStore = me.getStore('subscribedClientList');
						subscribedClientListStore.getProxy().setExtraParams({
							'clientBillingPoolId' : selectedRecord.get('clientBillingPoolId'),
							'eorId' : eorCmb.getValue()
						});
//						subscribedClientListStore.load();
						
						subscribedClientListStore.load(function(records,operation,success){
							if(success){
								Ext.MessageBox.hide();
								if(records.length > 0){						
									if (subscribedClientListStore) {
						            	var json = [];
						    			var selectedClients = "";
							            for(var i =0 ; i < subscribedClientListStore.getCount() ; i++) {
							                if (subscribedClientListStore.getAt(i).data.clientId) {
							                    if (selectedClients.length > 0) selectedClients += '","';
							                    selectedClients += subscribedClientListStore.getAt(i).data.clientId;
							                    json[i] = subscribedClientListStore.getAt(i).data.clientId; 
							                }
							            }							
										var itemSelectorField = me.lookupReference('billingPoolClientItemSelectorField');
										itemSelectorField.setValue(json);
									}
								}
							}
						});
					}
					
				});
			}
			

				
		}
	},
	
	onSaveBtnClick : function(){
		var me = this;
		me.currentForm = me.lookupReference('clientBillingPoolForm');
		me.currentGrid = me.lookupReference('clientBillingPoolGrid');
		var clientBillingPoolForm = me.lookupReference('clientBillingPoolsForm').getValues();
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		clientBillingPoolForm.eorId = eorCmb.getValue();
		
		
		var billingPoolClientDtoList = [];
		var itemSelectorFieldList = me.lookupReference('billingPoolClientItemSelectorField').getValue();
        for(var i =0 ; i < itemSelectorFieldList.length ; i++) {
        	billingPoolClientForm = me.lookupReference('billingPoolClientForm').getValues();
    		billingPoolClientForm.clientBillingPoolId = me.lookupReference('clientBillingPoolId').getValue();
            billingPoolClientForm.clientId = itemSelectorFieldList[i];
            billingPoolClientDtoList.push(billingPoolClientForm);
        }
        clientBillingPoolForm.billingPoolClientDtoList = billingPoolClientDtoList;
		
		var formFieldValues = clientBillingPoolForm;	
		
		// update the record
		if (formFieldValues.clientBillingPoolId != null && formFieldValues.clientBillingPoolId != '') {
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
		me.lookupReference('billingPoolClientItemSelectorField').getStore().removeAll();
		me.lookupReference('billingPoolClientItemSelectorField').clearValue();
		
	}
	
	/*saveFormDetails : function(currentGrid, currentForm, formFieldValues, isUpdate, isGridListRefresh) {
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
	
	function is called to save/delete/update/duplicate the form 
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
	}*/

});
