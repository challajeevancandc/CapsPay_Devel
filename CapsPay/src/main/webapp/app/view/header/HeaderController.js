/*
 * Header Section view controller
 */
Ext.define('CapsPay.view.header.HeaderController', {
			extend : 'Ext.app.ViewController',
			alias : 'controller.headerctrl',
			
			// Log off button code
			onLogOffBtnClick : function(btn, event, eOpts) {
				// remove the main view to the viewport
				Ext.Msg.show({
					title : 'Confirm',
					msg : 'Are you sure you want to logoff?',
					buttons : Ext.Msg.YESNO,
					icon : Ext.Msg.QUESTION,
					fn : function(btn) {
						if (btn === 'yes') {
							var mainView = Ext.ComponentQuery.query('app-main')[0];
							mainView.destroy();
							// clear the session storage
							sessionStorage.removeItem("CapsPayLoggedIn");
							Helper.setIsAdminApp(true);
							Ext.Ajax.setDefaultHeaders(
									{
										'securedToken': ''
									}
							);
							// Open login window
							Ext.widget('login');
						}
					}
				});
			},
			// Help button code
			onHelpBtnClick : function(btn, event, eOpts) {
				Ext.Msg.alert('Help', btn.getText());
			},
			
			// Eor Selection Code
			onEorSelection : function(cmb, record, eOpts) {
				var me = this;
				// store eor value in local storage
				localStorage.setItem('eorId', cmb.getValue());
				//clear the header store combo
				me.lookupReference('headerBatchType').reset();
				me.clearStoreData(true, true, true);
				//remove the dependent pages based upon Eor selection from tabpanel
				Helper.removeDependentTabItem('isEorHeaderDependent');
				//populate the client header combo based upon eor selection in header section
				me.getClientList(cmb.getValue(), "", 0 );
			},
			// Client Selection Code
			onClientSelect : function(cmb, record, eOpts) {
				var me = this;
				// store client value in local storage
				me.lookupReference('headerBatchType').reset();
				localStorage.setItem('clientId', me.lookupReference('headerClientCombo').getValue());
				localStorage.setItem('clientName', me.lookupReference('headerClientCombo').getRawValue());
				//clear the header store combo
				me.clearStoreData(false, true, true);
				//remove the dependent pages based upon client selection from tabpanel
				Helper.removeDependentTabItem('isClientHeaderDependent');
//				Helper.setClientId(record.get('clientId'));
				Helper.setClientId(me.lookupReference('headerClientCombo').getValue());
				Helper.setProjectId(0);
				if (Helper.getIsAdminApp()) {
					if (Helper.isClientUser()) {
	        			//show recent projects
						me.getRecentProjectComboListByClientId(me.lookupReference('headerClientCombo').getValue());
	        		} else {
	        			//show all projects
	        			me.getAllProjectComboList(me.lookupReference('headerClientCombo').getValue(), Helper.getProjectId());
	        		}
				} else {
					//show all projects
					me.getAllProjectComboList(me.lookupReference('headerClientCombo').getValue(), Helper.getProjectId());
				} 
								
    			if(record != null && record.get('trackingKeySetId')) {
    				me.getTrackingKeyDetail(Helper.getClientId(), 0, record.get('trackingKeySetId'));
    			} else {
    				//fetches just current client data
        			me.getCurrentClientDetail(Helper.getClientId());
    			}
			},
			onClientEnter :  function(field, e) {
				var me = this;
                if (e.getKey() == e.ENTER) {
                	localStorage.setItem('clientId', '0');
					localStorage.setItem('clientName', '');
					//clear the header store combo
					me.clearStoreData(false, true, true);
                	// add code here on enter button 
					me.closeClientTabs();
                	Helper.setClientId(0);
                	me.refreshClientList();	
                }
            },
            
            closeClientTabs : function() {
            	var me = this;
            	var projectComboStore =  me.getStore('projectComboList');
				projectComboStore.removeAll();
				//Clear the Batch list store data
				var batchComboStore =  me.getStore('batchComboList');
				batchComboStore.removeAll();
            	//this.getAllProjectComboList();
            	// write code here to remove the clients panel, projects panel,batch panel
            	// get tabPanel object
        		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
        		var clientTab = Ext.ComponentQuery.query('client-client');
        		var projectTab = Ext.ComponentQuery.query('client-projects');
        		var batchTab = Ext.ComponentQuery.query('project-batches');
            	if (clientTab) {
            		tabPanel.remove(clientTab[0]);
            	}
            	if (projectTab) {
            		tabPanel.remove(projectTab[0]);
            	}
            	if (batchTab) {
            		tabPanel.remove(batchTab[0]);
            	}
            	
            	/*currentIdProject = "";
        		currentIdBatch = "";
        		currentContractType = "";
        		projectChanger.wipe();
        		batchChanger.wipe();
        		
        		projectChanger.refreshList();

        		Component[] items = centerPanel.getItems();
        		for (int i = 0; i < items.length; i++) {
        			Panel panel = (Panel) items[i];
        			if (panel.isClosable()) {
        				BWPanel temp = (BWPanel) panel;
        				if (temp.isClientPanel()
        				|| temp.isProjectPanel()
        				|| temp.isBatchPanel()) {
        					centerPanel.remove(panel);
        				}
        			}
        		}*/
            },
            
            refreshClientList : function() {
            	var me = this;
        		var eorCombo = me.lookupReference('headerEorCombo');
            	var clientCombo = me.lookupReference('headerClientCombo');
            	if (Helper.getClientId() > 0) {
            		//if user locked to one client, don't fetch data
            		var clientStore = me.getStore('clientComboList');
            		//remove the dependent pages based upon client selection from tabpanel
    				Helper.removeDependentTabItem('isClientHeaderDependent');
    				Helper.removeDependentTabItem('isProjectHeaderDependent');
    				Helper.removeDependentTabItem('isBatchHeaderDependent');
    				
    				// search for client name in existing store data if not find then make remote method call to fetch client list
                	var recordIndex = clientStore.findExact('clientName',clientCombo.getRawValue(), 0, true, false, false);
                	if (recordIndex >= 0) {
                		clientStore.sort('clientName', 'Asc');
                		var record = clientStore.getAt(recordIndex);
                		clientCombo.setValue(record.get('clientId'));
                		if (Helper.getProjectId() > 0) {
                			//fetches both client and project data
                			me.getTrackingKeyDetail(Helper.getClientId(), Helper.getProjectId(), Helper.getTrackingKeySetId());
                		} else {
                			//fetches just client data
                			me.getCurrentClientDetail(Helper.getClientId());
                		}
                	}
                	else {
                		me.getClientList(eorCombo.getValue(),'', 0);
                	}
            	} else {
            		if (Helper.getEorId() > 0) {
            			me.getClientList(eorCombo.getValue(), clientCombo.getRawValue(), clientCombo.getValue());
            		}
            	}
            },
            
            /*
        	 * Fetch the tracking-key set for the current project.
        	 * This enables the system to display the appropriate names for each of the tracking keys. 
        	 */
            getTrackingKeyDetail : function(clientId, projectId, trackingKeySetId) {
            	var me = this;
            	//fetch current client data
            	if(clientId != null && clientId != 0)
            	me.getCurrentClientDetail(clientId);
            	//fetch current project data
            	if(projectId != null && projectId != 0)
            	me.getCurrentProjectDetail(projectId);
            	// fetch current tracking key detail based upon client/project
            	if(trackingKeySetId != null && trackingKeySetId != 0)
            	me.getCurrentTrackingSetDetail(trackingKeySetId);
            },
            
            getCurrentTrackingSetDetail : function(trackingKeySetId) {
        		var currentProjectDataStore = Helper.getStoreObject('trackingKeySetController/getCurrentTrackingKeySetDetailByTrackingKeySetId','CapsPay.model.system.TrackingKeySet',{'trackingKeySetId' : trackingKeySetId},false);
        		currentProjectDataStore.load(function(records, operation,success) {
        			if (success) {
        				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
        					 var record = Ext.decode(operation._response.responseText)[0];
        	                 if (record) { 
        	                	 Helper.setCurrentTrackingKeyData(record);
        	                 }
        				}
        			}
        		});
            },
            
            getCurrentProjectDetail : function(projectId) {
            	// setting project id
            	Helper.setProjectId(projectId);
        		var currentProjectDataStore = Helper.getStoreObject('projectController/getCurrentProjectDetailByProjectId','CapsPay.model.project.Batches',{'projectId' : projectId},false);
        		currentProjectDataStore.load(function(records, operation,success) {
        			if (success) {
        				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
        					 var record = Ext.decode(operation._response.responseText)[0];
        	                 if (record) { 
        	                	 Helper.setCurrentProjectData(record);
        	                 }
        				}
        			}
        		});
            },
            
            getCurrentClientDetail : function(clientId) {
        		var currentClientDataStore = Helper.getStoreObject('clientsController/getCurrentClientDetailByClientId','CapsPay.model.client.Clients',{'clientId' : clientId},false);
        		currentClientDataStore.load(function(records, operation,success) {
        			if (success) {
        				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
        					 var record = Ext.decode(operation._response.responseText)[0];
        	                 if (record) { 
        	                	 // setting current client data
        	                	 Helper.setCurrentClientData(record);
        	                	 Helper.setClientId(record.clientId);
        	                 }
        				}
        			}
        		});
            },
            
            getCurrentBatchDetail : function(batchId) {
        		var currentBatchDataStore = Helper.getStoreObject('batchController/getCurrentBatchDetailByBatchId','CapsPay.model.project.Batches',{'batchId' : batchId},false);
        		currentBatchDataStore.load(function(records, operation,success) {
        			if (success) {
        				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
        					 var record = Ext.decode(operation._response.responseText)[0];
        	                 if (record) { 
        	                	 // setting current client data
        	                	 Helper.setCurrentBatchData(record);
        	                	 Helper.setBatchId(record.batchId);
        	                 }
        				}
        			}
        		});
            },
            
           setAllHeaderComboDetail : function(clientId,projectId,batchId) {
            	var me = this;
            	var clientDetailStore = me.getStore('currentClientDetailByClientId');
            	clientDetailStore.getProxy().setExtraParams({'clientId' : clientId});
            	clientDetailStore.load(function(store,records,success) {
            		if (success) {
            			if (store.length > 0) {
            				//set client name
            				me.lookupReference('headerClientCombo').getStore().removeAll();
            				me.lookupReference('headerClientCombo').getStore().add(store[0].data);
            				me.lookupReference('headerClientCombo').setValue(clientId);
            				// storing clientId and client Name value
                			localStorage.setItem('clientId', clientId);
                			Helper.setClientId(clientId);
                			localStorage.setItem('clientName', me.lookupReference('headerClientCombo').getRawValue());
            				//load projects related to client
            				 if (me.lookupReference('headerProjectCombo')) {
    	                		// me.getAllProjectComboList(store[0].get('clientId'),0);
    	                		 var projectComboStore =  me.getStore('projectComboList');
    	                     	projectComboStore.getProxy().setExtraParams({'clientId' : clientId,'projectId' : 0});
    	                     	projectComboStore.load(function(records,operation,success) {
    	                     		if (success) {
    	                     			if (records.length > 0) {
    	                     				// storing the project id
    	                     				localStorage.setItem('projectId', projectId);
    	                     				Helper.setProjectId(projectId);
    	                     				me.lookupReference('headerProjectCombo').setValue(projectId);
    	                     				//load the tracking key detail
    	                     				me.getTrackingKeyDetail(clientId, projectId, projectComboStore.getAt(0).get('trackingKeySetId'));
    	                     				//get batch  detail
    	                     				var batchComboStore =  me.getStore('batchComboList');
    	                                	batchComboStore.getProxy().setExtraParams(
    	                                			{'projectId' : projectId,
    	                                			 'batchStatus' : null,
    	                                			 'batchType' : null,
    	                                			 'isClientUser' : Helper.isClientUser() == true ? 0 : 1
    	                                			});
    	                                	batchComboStore.load(function(records,operation,success) {
    	                                		if (success) {
    	                                			if (records.length > 0) {
    	                                				// storing the batchId
    	        	                     				localStorage.setItem('batchId', batchId);
    	        	                     				Helper.setBatchId(batchId);
    	        	                     				me.getCurrentBatchDetail(batchId);
    	        	                    				//set the batch Number in batch combo
    	        	            						var headerBatchCombo = me.lookupReference('headerBatchCombo');
    	        	            						var selectedBatch = headerBatchCombo.findRecordByValue(batchId);
    	        	            						headerBatchCombo.select(selectedBatch);
    	        	            						headerBatchCombo.fireEvent('select',headerBatchCombo,selectedBatch);
    	                                			}
    	                                				
    	                                		}
    	                                	});
    	                     				
    	                     			}
    	                     		}
    	                     	});
    	                	 }
            			}
            		}
            	});
            	
            	},
            
            getClientList : function(eorId,clientName, clientId) {
            	var me = this;
            	var clientStore = me.getStore('clientComboList');
            	Helper.removeDependentTabItem('isClientHeaderDependent');
            	clientStore.getProxy().setExtraParams({
            		'eorId' : eorId,
            		'clientName' : clientName,
            		'clientId' : (clientId == null ? 0 : clientId)
            	});
            	clientStore.load(function(records,operation, success) {
            		if (success) {
            			if (records.length == 1) {
            				//if only one record is there then select the client automatically
            				var selectedRecord = clientStore.getAt(0);
            				if (selectedRecord == null) {
            					selectedRecord = records[0];
            				}
    						var headerClientCombo = me.lookupReference('headerClientCombo');
    						headerClientCombo.select(selectedRecord);
    						headerClientCombo.fireEvent('select',headerClientCombo,selectedRecord);
            			} else if (records.length == 0) {
            				Helper.showMessage('Information', 'The client you entered does not exist.', null, Ext.MessageBox.INFO);
            				//if client is not there then load default client list
//            				me.getClientList(eorId, '',  0);
            			}/* else {
            				if(me.lookupReference('headerClientCombo'))
            				me.lookupReference('headerClientCombo').expand();
            			}*/
            		}
            		
            	});
            },
			// Project Selection Code
            onProjectSelect : function(cmb, record, eOpts) {
            	var me = this;
            	//clear the header store combo
            	me.lookupReference('headerBatchType').reset();
            	me.clearStoreData(false, false, true);
            	// store projectId
            	localStorage.setItem('projectId', me.lookupReference('headerProjectCombo').getValue());
            	Helper.removeDependentTabItem('isProjectHeaderDependent');
            	var batchType = me.lookupReference('headerBatchType');
            	if (Helper.getIsAdminApp()) {
            		if (me.lookupReference('headerProjectCombo').getRawValue() == 'Open Batches') {
            			me.getBatchComboList(me.lookupReference('headerProjectCombo').getValue(),'Open', 'Crew');
    				} else { //  all batches
    					me.getBatchComboList(me.lookupReference('headerProjectCombo').getValue());
    				}
				} else {
					me.getBatchComboList(me.lookupReference('headerProjectCombo').getValue());
				}
            	
            	Helper.setProjectId(me.lookupReference('headerProjectCombo').getSelectedRecord().get('projectId'));
            	Helper.setContractType(me.lookupReference('headerProjectCombo').getSelectedRecord().get('contractType'));
            	Helper.setTrackingKeySetId(me.lookupReference('headerProjectCombo').getSelectedRecord().get('trackingKeySetId'));
            	me.getTrackingKeyDetail(Helper.getClientId(),Helper.getProjectId(), Helper.getTrackingKeySetId());
            	me.closeProjectTabs();
            	
            	Helper.setBatchId(null);
            	Helper.setBatchType(null);
            	            	
			},
			onProjectEnter :  function(field, e) {
                if (e.getKey() == e.ENTER) {
                	//localStorage.setItem('projectId', '0');
                	// add code here on enter button 
                }
            },
            
            closeProjectTabs : function() {
            	var me = this;
            /*	//Clear the Batch list store data
				var batchComboStore =  me.getStore('batchComboList');
				batchComboStore.removeAll();
				me.getBatchComboList(me.lookupReference('headerProjectCombo').getValue(),null, null);*/
				
            	var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
        		/*var projectTab = Ext.ComponentQuery.query('client-projects');*/
        		var batchTab = Ext.ComponentQuery.query('project-batches');
            	
            	/*if (projectTab) {
            		tabPanel.remove(projectTab[0]);
            	}*/
            	if (batchTab) {
            		tabPanel.remove(batchTab[0]);
            	}
            },
            
            getAllProjectComboList : function(clientId, projectId) {
            	var me = this;
            	var projectComboStore =  me.getStore('projectComboList');
            	projectComboStore.getProxy().setExtraParams({'clientId' : clientId,'projectId' : projectId});
            	projectComboStore.load(function(records,operation,success) {
            		if (success) {
            			if (records.length == 1) {
    						var headerProjectCombo = me.lookupReference('headerProjectCombo');
    						var selectedProject = headerProjectCombo.findRecordByValue(projectComboStore.first().data.projectId);
    						headerProjectCombo.select(selectedProject);
    						headerProjectCombo.fireEvent('select',headerProjectCombo,selectedProject);
            			}
            			 
            		}
            	});
            },
            
            getRecentProjectComboListByClientId : function(clientId) {
            	var me = this;
            	var projectComboStore =  me.getStore('projectComboList');
            	projectComboStore.getProxy().setExtraParams({'clientId' : clientId});
        		projectComboStore.getProxy().url = 'projectController/getRecentProjectHeaderComboListByClientId';
            	projectComboStore.load(function(records,operation,success) {
            		if (success) {
            			if (records.length > 0)
            				me.lookupReference('headerProjectCombo').setValue(projectComboStore.first().data.projectId);
            		}
            	});
            },
			// Batch type Selection Code
            onBatchTypeSelect : function(cmb, record, eOpts) {
            	var me = this;
				if (cmb.getRawValue() == 'Open Batches') {
					me.getBatchComboList(me.lookupReference('headerProjectCombo').getValue(),'Open', 'Crew'); //batchType
				} else { //  all batches
					me.getBatchComboList(me.lookupReference('headerProjectCombo').getValue(),null, null);
				}
			},
			// Batch Value Change Code
			onBatchSelect : function(cmb, record, eOpts) {
				var me = this;
				if (record) {
					// store selected batch id
					localStorage.setItem('batchId', cmb.getValue());
					Helper.removeDependentTabItem('isBatchHeaderDependent');
	            	Helper.setBatchId(record.get('batchId'));
	            	Helper.setBatchType(record.get('batchType'));
	            	me.getCurrentBatchDetail(Helper.getBatchId());
					/*var batchCombo = me.lookupReference('headerBatchCombo');
					// search for batch
                	var batchStore = me.getStore('batchComboList');
                	var recordIndex = batchStore.findExact('batchId', parseInt(batchCombo.getValue()));*/
                	if(Helper.getIsAdminApp()) {
                		me.openTimecardScreen();
                	}
				}
			},
			
			loadClientAndProject : function(field) {
				var me = this;
            	// store reset batch id
				localStorage.setItem('batchId', '0');
            	// add code here on enter button click 
            	var batchCombo = me.lookupReference('headerBatchCombo');
            	// search for batchid in existing store
            	var batchStore = me.getStore('batchComboList');
            	var recordIndex = batchStore.findExact('batchId',parseInt(batchCombo.getRawValue()));
            	// check for valid batch number
            	if(recordIndex < 0) {
            		var regExp = /^\.?\d+$/;
                	if (!regExp.test(batchCombo.getRawValue().trim())) {
                		Helper.showMessage('Information','Please enter valid batch number', null, Ext.MessageBox.INFO);
                		batchCombo.setValue('');
                		return ;
                	}
            	}
            	if (recordIndex >= 0) {
            		if(Helper.getIsAdminApp()) {
                		me.openTimecardScreen();
                	}
            	} else {
            		me.getBatchDetailByBatchNumber(field.getRawValue().trim(), me.lookupReference('headerEorCombo').getValue(), 0);
            	}
            
			},
			
			onBatchEnter : function(field, e) {
				var me = this;
                if (e.getKey() == e.ENTER) {
                	me.loadClientAndProject(field);
                	
                	/*
                	// store reset batch id
					localStorage.setItem('batchId', '0');
                	// add code here on enter button click 
                	var batchCombo = me.lookupReference('headerBatchCombo');
                	// search for batchid in existing store
                	var batchStore = me.getStore('batchComboList');
                	var recordIndex = batchStore.findExact('batchId',parseInt(batchCombo.getRawValue()));
                	// check for valid batch number
                	if(recordIndex < 0) {
                		var regExp = /^\.?\d+$/;
                    	if (!regExp.test(batchCombo.getRawValue().trim())) {
                    		Helper.showMessage('Information','Please enter valid batch number', null, Ext.MessageBox.INFO);
                    		batchCombo.setValue('');
                    		return ;
                    	}
                	}
                	
                	if (recordIndex >= 0) {
                		if(!Helper.getIsAdminApp()) {
                    		me.openTimecardScreen();
                    	}
        				
        				
                	} else {
                		me.getBatchDetailByBatchNumber(field.getRawValue(),me.lookupReference('headerEorCombo').getValue(), 0);
                	}
                */}
            },
            
            openTimecardScreen : function() {
            	var me = this;
        		// get tabPanel object
        		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
//        		var batchTab = Ext.ComponentQuery.query('project-batches',tabPanel)[0];
        		//close the batch tab
//        		if (batchTab)
//        		tabPanel.remove(batchTab);
				Helper.showScreen("Timecards", "Timecards", 'timecards-icon', 'batch-timecard', me);
				//select  the node
				var menuList = Ext.ComponentQuery.query('#menuList')[0];
				var menuListStore = menuList.getStore();
				var recordIndex = menuListStore.findExact( 'text', 'Timecards'); 
				if (recordIndex >= 0 ) {
					menuList.getSelectionModel().select(recordIndex);
				}
				
				if (Helper.isClientUser() || Helper.isProjectUser()) {
					me.removeAllTabs(tabPanel); // No tabs in external-client mode
				}
            },
            
            removeAllTabs : function(tabPanel) {
            	for(var i = 0; i <=  tabPanel.items.length; i++) {
            		tabPanel.remove(tabPanel.items[i]);
            	}
            },
            
            // code to get the all batches and open batches
            getBatchComboList : function(projectId ,batchStatus, batchType ) {
            	var me = this;
            	me.lookupReference('headerBatchCombo').clearValue();
            	me.getStore('batchComboList').removeAll();
            	var batchComboStore =  me.getStore('batchComboList');
            	batchComboStore.getProxy().setExtraParams(
            			{'projectId' : projectId,
            			 'batchStatus' : batchStatus,
            			 'batchType' : batchType,
            			 'isClientUser' : Helper.isClientUser() == true ? 0 : 1
            			});
            	batchComboStore.load(function(records,operation,success) {
            		if (success) {
            			if (batchComboStore.getCount() > 0) {
            				var batchId = 0;
            				if(localStorage.getItem('batchId') != 0) {
            					batchId = localStorage.getItem('batchId');
            				} else {
            					batchId = batchComboStore.first().data.batchId;
            				}
            				//set the batch Number in batch combo
    						var headerBatchCombo = me.lookupReference('headerBatchCombo');
    						var selectedBatch = headerBatchCombo.findRecordByValue(batchId);
    						headerBatchCombo.select(selectedBatch);
    						headerBatchCombo.fireEvent('select',headerBatchCombo,selectedBatch);
            				
            				// storing batch id value
            				if(selectedBatch) {
            					localStorage.setItem('batchId', selectedBatch.get('batchId'));
                				localStorage.setItem('batchType', selectedBatch.get('batchType')); 
                				Helper.setBatchId(selectedBatch.get('batchId'));
                				Helper.setBatchType(selectedBatch.get('batchType')); 
                				me.getCurrentBatchDetail(Helper.getBatchId());
            				}
            			}	
            		}
            	});
            },
            getBatchDetailByBatchNumber : function(batchId, eorId, clientId) {
            	var me = this;
            	var batchDetailStore = this.getStore('batchDetailByBatchNumber');
            	batchDetailStore.getProxy().setExtraParams({'batchId' : batchId, 'eorId' : eorId, 'clientId' : clientId});
            	batchDetailStore.load(function(store,records,success) {
            		if (success) {
            			if (store.length > 0) {
            				var batchId = store[0].get('batchId');
                			var eorId = store[0].get('eorId');
                			var projectId = store[0].get('projectId');
                			var clientId = store[0].get('clientId');
                			//set eor id
                			me.lookupReference('headerEorCombo').setValue(eorId);
                			//storing eor value
                			localStorage.setItem('eorId', eorId);
                			Helper.removeDependentTabItem('isClientHeaderDependent');
                			//set header combo detail
                			me.setAllHeaderComboDetail(clientId,projectId,batchId);
            			} else {
            				//resetting local storage value
            				me.resetLocalStorageValue();
            				Helper.showMessage('Information', 'The batch you entered does not exist.', null, Ext.MessageBox.INFO);
            			}
            		}
            	});
            	
            },
            afterAppHeaderViewRender : function() {
            	
            	/*if (!Helper.isClientUser() || Helper.isVenueClient()) {
            		this.lookupReference('headerBatchType').hide();
        		}*/
            	
            	/*if (Helper.isVenueClient()) {
					//open batches
					this.lookupReference('headerBatchType').setValue(0);
					var record = this.lookupReference('headerBatchType').getStore().getAt(0);
					this.lookupReference('headerBatchType').select(record);
				} else {
					//all batches
					this.lookupReference('headerBatchType').setValue(1);
					var record = this.lookupReference('headerBatchType').getStore().getAt(1);
					this.lookupReference('headerBatchType').select(record);
				}*/
            },
			setDefaultEorValue : function(store, records, success) {
				var me = this;
				if (store.getCount() > 0) {
					// setting the EOR COMBO default value(header section) on
					// initialization of view model(header view model)
					var eorCombo = me.lookupReference('headerEorCombo');
					if (localStorage.getItem('eorId') != '0') {
						eorCombo.setValue(localStorage.getItem('eorId'));
					} else {
						eorCombo.setValue(store.first().data.eorId);
						localStorage.setItem('eorId', eorCombo.getValue());
					}
					
					Helper.setEorId(eorCombo.getValue());
					//populate the client combo based upon eor selection in header section
					var clientComboStore = me.getStore('clientComboList');
					if (localStorage.getItem('clientId') != '0') {
						me.fetchSavedHeaderDetail(clientComboStore);
					} else {
						Helper.getStoreRecordsBasedUponId(clientComboStore,eorCombo);
					}
				}

			},
			
			fetchSavedHeaderDetail : function(clientComboStore) {
				var me = this;
				var eorCombo = me.lookupReference('headerEorCombo');
				var headerClientCombo = me.lookupReference('headerClientCombo');
				var headerProjectCombo = me.lookupReference('headerProjectCombo');
				
				clientComboStore.getProxy().setExtraParams({
							'eorId' : eorCombo.getValue(),
							'clientId' : (localStorage.getItem('clientId') == null ? 0 : localStorage.getItem('clientId'))
							/*,
							'clientName'  : localStorage.getItem('clientName')*/
						});
				clientComboStore.load(function(records, operation, success) {
					if (success) {
						var recordIndex = clientComboStore.findExact( 'clientId', parseInt(localStorage.getItem('clientId'))); 
						if (recordIndex >= 0 ) {
							//select header client
							headerClientCombo.setValue(localStorage.getItem('clientId'));
							//if external User 
							if (Helper.getLoginData().clientId != 0) {
								me.lookupReference('headerEorCombo').hide();
								me.lookupReference('headerEorComboDspField').show();
								/*me.lookupReference('headerEorComboDspField').setValue(me.lookupReference('headerEorCombo').getRawValue());*/
								
								me.lookupReference('headerClientCombo').hide();
								me.lookupReference('headerClientComboDspField').show();
								me.lookupReference('headerClientComboDspField').setValue(me.lookupReference('headerClientCombo').getRawValue());
								me.lookupReference('headerBatchType').hide();
							}
							
							if (localStorage.getItem('projectId') == '0') {
								//load current tracking key detail,current client data and current project data
								me.getTrackingKeyDetail(localStorage.getItem('clientId'), localStorage.getItem('projectId'), clientComboStore.getAt(recordIndex).get('trackingKeySetId') );
							}
							//load projects related to clientid
							var projectComboStore =  me.getStore('projectComboList');
							if (localStorage.getItem('projectId') != '0') {
								//load specific project
								projectComboStore.getProxy().setExtraParams({'clientId' : headerClientCombo.getValue()});
								//projectComboStore.getProxy().setExtraParams({'clientId' : headerClientCombo.getValue(), 'projectId' : localStorage.getItem('projectId')});
				            	projectComboStore.load(function(records,operation,success) {
				            		if (success) {
				            			if (projectComboStore.getCount() > 0) {
				            				var recordIndex = projectComboStore.findExact( 'projectId', parseInt(localStorage.getItem('projectId'))); 
				            				//load current tracking key detail,current client data and current project data
											me.getTrackingKeyDetail(localStorage.getItem('clientId'), localStorage.getItem('projectId'), projectComboStore.getAt(recordIndex).get('trackingKeySetId'));if (recordIndex >= 0 ) {
												headerProjectCombo.setValue(localStorage.getItem('projectId'));
												
												//if external User 
												if (Helper.getLoginData().projectId != 0) {
													me.lookupReference('headerProjectCombo').hide();
													me.lookupReference('headerProjectComboDspField').show();
													me.lookupReference('headerProjectComboDspField').setValue(me.lookupReference('headerProjectCombo').getRawValue());
												}
											}
											//load batch list related to project
											if (localStorage.getItem('batchId') != '0') {
												me.getBatchComboList(headerProjectCombo.getValue(), null, null);
											}  else {
												me.getBatchComboList(headerProjectCombo.getValue(), null, null);
											}
											// end of loading batch
										}
				            		}
				            	});
							} else {
								//load all projects
								me.getAllProjectComboList(headerClientCombo.getValue(), 0);
							}
							//end of project load
						}
					}
				});
			},
			
			resetLocalStorageValue : function() {
				localStorage.setItem('eorId', 0);
				localStorage.setItem('clientId', 0);
				localStorage.setItem('clientName', '');
				localStorage.setItem('projectId', 0);
				localStorage.setItem('batchId', 0);
				localStorage.setItem('batchType', '');
			},
			
			clearStoreData : function(isClientClear, isProjectClear, isBatchClear) {
				var me = this;
				if (isClientClear) {
					me.getStore('clientComboList').removeAll();
					me.lookupReference('headerClientCombo').setValue('');
					localStorage.setItem('clientId', 0);
					localStorage.setItem('clientName', '');
					Helper.setClientId(0);
				}
				if (isProjectClear) {
					me.getStore('projectComboList').removeAll();
					me.lookupReference('headerProjectCombo').setValue('');
					localStorage.setItem('projectId', 0);
					Helper.setProjectId(0);
				}
				if (isBatchClear) {
					me.getStore('batchComboList').removeAll();
					me.lookupReference('headerBatchCombo').setValue('');
					localStorage.setItem('batchId', 0);
					localStorage.setItem('batchType', "");
					Helper.setBatchId(0);
				}
			}
			
			
		});
