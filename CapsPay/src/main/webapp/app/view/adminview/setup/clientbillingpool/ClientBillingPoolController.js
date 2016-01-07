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

});
