/*
 * Header Section view controller
 */
Ext.define('CapsPay.view.header.HeaderController',
		{
			extend : 'Ext.app.ViewController',
			alias : 'controller.headerctrl',
			
			// Log off button code
			onLogOffBtnClick : function(btn, event, eOpts) {
				// remove the main view to the viewport
				var mainView = Ext.ComponentQuery.query('app-main')[0];
				mainView.destroy();
				// clear the session storage
				sessionStorage.removeItem("CapsPayLoggedIn");
				
				Ext.Ajax.setDefaultHeaders(
						{
							'securedToken': ''
						}
				);
				
				// Open login window
				Ext.widget('login');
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
				localStorage.setItem('clientId', cmb.getValue());
				localStorage.setItem('clientName', cmb.getRawValue());
				//clear the header store combo
				me.clearStoreData(false, true, true);
				//remove the dependent pages based upon client selection from tabpanel
				Helper.removeDependentTabItem('isClientHeaderDependent');
				Helper.setClientId(record.get('clientId'));
				Helper.setProjectId(0);
				if (!Helper.getIsAdminApp()) {
					if (Helper.isClientUser()) {
	        			//show recent projects
						me.getRecentProjectComboListByClientId(this.lookupReference('headerClientCombo').getValue());
	        		} else {
	        			//show all projects
	        			me.getAllProjectComboList(this.lookupReference('headerClientCombo').getValue(), Helper.getProjectId());
	        		}
				} else {
					//show all projects
					me.getAllProjectComboList(this.lookupReference('headerClientCombo').getValue(), Helper.getProjectId());
				} 
				
				//fetches just current client data
    			me.getCurrentClientDetail(Helper.getClientId());
				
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
            	var projectComboStore =  this.getStore('projectComboList');
				projectComboStore.removeAll();
				//Clear the Batch list store data
				var batchComboStore =  this.getStore('batchComboList');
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
                			me.getTrackingKeyDetail(Helper.getClientId(), Helper.getProjectId());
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
            			this.getClientList(eorCombo.getValue(), clientCombo.getRawValue(), clientCombo.getValue());
            		}
            	}
            },
            
            getTrackingKeyDetail : function(clientId,projectId) {
            	var me = this;
            	//fetch current client data
            	me.getCurrentClientDetail(clientId);
            	//fetch current project data
            	me.getCurrentProjectDetail(projectId);
            	
            	if (Helper.getTrackingKeySetId() != me.currentTrackingKeySetId) {
            		//this.getCurrentTrackingSetDetail(this.currentTrackingKeySetId);
        		}
            },
            
            getCurrentTrackingSetDetail : function(trackingKeySetId) {
            	var me = this;
            	if ((me.currentTrackingKeySetId.length > 0)) {
            		//xml file getOneSuTrackingKeySetList
            		var readOperationStore = Helper.getReadOperationStore('trackingKeySetController/getCurrentTrackingKeySetDetailByTrackingKeySetId',{'trackingKeySetId' : trackingKeySetId});
            		readOperationStore.fields = [
            					{
            						name : 'trackingKeySetId',
            						defaultValue : 0,
            						type : 'int'
            					},
            					{
            						name : 'setName',
            						type : 'string'
            					},
            					{
            						name : 'tk1Name',
            						type : 'string'
            					},
            					{
            						name : 'tk1Allow',
            						type : 'int'
            					},
            					{
            						name : 'tk1Req',
            						type : 'int'
            					},
            					{
            						name : 'tk2Name',
            						type : 'string'
            					},
            					{
            						name : 'tk2Allow',
            						type : 'int'
            					},
            					{
            						name : 'tk2Req',
            						type : 'int'
            					},
            					{
            						name : 'tk3Name',
            						type : 'string'
            					},
            					{
            						name : 'tk3Allow',
            						type : 'int'
            					},
            					{
            						name : 'tk3Req',
            						type : 'int'
            					},
            					{
            						name : 'tk4Name',
            						type : 'string'
            					},
            					{
            						name : 'tk4Allow',
            						type : 'int'
            					},
            					{
            						name : 'tk4Req',
            						type : 'int'
            					},
            					{
            						name : 'tk5Name',
            						type : 'string'
            					},
            					{
            						name : 'tk5Allow',
            						type : 'int'
            					},
            					{
            						name : 'tk5Req',
            						type : 'int'
            					},
            					{
            						name : 'tk6Name',
            						type : 'string'
            					},
            					{
            						name : 'tk6Allow',
            						type : 'int'
            					},
            					{
            						name : 'tk6Req',
            						type : 'int'
            					},
            					{
            						name : 'tk7Name',
            						type : 'string'
            					},
            					{
            						name : 'tk7Allow',
            						type : 'int'
            					},
            					{
            						name : 'tk7Req',
            						type : 'int'
            					},
            					{
            						name : 'tk8Name',
            						type : 'string'
            					},
            					{
            						name : 'tk8Allow',
            						type : 'int'
            					},
            					{
            						name : 'tk8Req',
            						type : 'int'
            					},
            					{
            						name : 'tk9Name',
            						type : 'string'
            					},
            					{
            						name : 'tk9Allow',
            						type : 'int'
            					},
            					{
            						name : 'tk9Req',
            						type : 'int'
            					},
            					{
            						name : 'tk10Name',
            						type : 'string'
            					},
            					{
            						name : 'tk10Allow',
            						type : 'int'
            					},
            					{
            						name : 'tk10Req',
            						type : 'int'
            					},
            					{
            						name : 'deleted',
            						type : 'int'
            					},
            					{
            						name : 'updateCount',
            						type : 'int'
            					},
            					{
            						name : 'updateUser',
            						type : 'int'
            					},
            					{
            						name : 'updateDatetime',
            						type : 'date',
            						convert : function(v, record) {
            							return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
            						}
            					} ];
            		
            		readOperationStore.load(function(store, records, success) {
            			 if (success) {
        	                 var record = Ext.decode(records._response.responseText).d;
        	                 if (record) {
        	                	// page.trackingKeyData = retData;
        	         			//page.savedIdTrackingKeySet = page.currentIdTrackingKeySet;
        	                	 Helper.setTrackingKeySetId(me.currentTrackingKeySetId);
        	                 }
            			 }
            		});
            }
            },
            
            getCurrentProjectDetail : function(projectId) {
            	//this.projectId // reprensenting the curren tproject id
            	//Helper.getProjectId() // representing savedprojectid
            	/*if ((this.currentProjectId.toString().length > 0) && (Helper.getProjectId() != this.currentProjectId)) {
            		Helper.setProjectId(this.currentProjectId);
            		var currentProjectDetailStore = this.getStore('currentProjectDetailList');
            		currentProjectDetailStore.getProxy().setExtraParams({'projectId' : projectId});
            		currentProjectDetailStore.load(function(store,records,success) {
            			if (success) {
            			}
            		});
            		
            		Helper.getProjectId(this.currentProjectId)
            		var me = this;
            		var readOperationStore = Helper.getReadOperationStore('projectController/getCurrentProjectDetailByProjectId',{'projectId' : projectId});
            		readOperationStore.fields = [{name : 'projectId'},{name : 'projectName'},{name : 'description'},{name : 'contractType'},{name : 'budget'},{name : 'allowWalkingMeals'},
            		                         	{name : 'waiveMp'},{name : 'isNoBillingCutoffs'},{name : 'isEmailReportstoClient'},{name : 'isZipReports'},{name : 'isSendCheckToClient'},{name : 'checkStubDetail'},{name : 'optionToWaiveMp'},{name : 'jobNumber'},
            		                         	{name : 'useFrenchHours'},{name : 'ignorePremiumOt'},{name : 'forceZeroScale'},{name : 'isActive'},{name : 'contactName'},{name : 'contactEmail'},{name : 'contactPhone'},{name : 'startOfProducersWeek'},
            		                         	{name : 'amJobNumber'},{name : 'trackingKeySetId'},{name : 'clientId'},{name : 'unionJurisdictionId'},{name : 'wcompTypeCode'},{name : 'allowPayBelowScale'},{name : 'amDept'},{name : 'workZone'},
            		                         	{name : 'defaultOnProd'},{name : 'defaultTimeIn'},{name : 'defaultTimeM1Out'},{name : 'defaultTimeM1In'},{name : 'defaultTimeOut'},{name : 'tk1Val'},{name : 'tk2Val'},{name : 'tk3Val'},
            		                         	{name : 'tk4Val'},{name : 'tk5Val'},{name : 'tk1Name'},,{name : 'tk1Allow'},{name : 'tk2Name'},{name : 'tk2Allow'},{name : 'tk3Name'},{name : 'tk3Allow'},{name : 'tk4Name'},{name : 'tk4Allow'},{name : 'tk5Name'},
            		                         	{name : 'tk5Allow'},{name : 'projectCategory'},{name : 'projectSpecialRule'},{name : 'projectUserId'},{name : 'locationId'},{name : 'useCostcodeMapping'},{name : 'travelAtOtPremRate'},{name : 'deleted'},{name : 'updateCount'}
            		                         	,{name : 'updateDatetime'},{name : 'updateUser'},{name : 'reportGroupId'}
            		                         	];
            		readOperationStore.load(function(store, records, success) {
            			 if (success) {
        	                 var record = Ext.decode(records._response.responseText).d;
        	                 if (record) {
        	                	 this.contractType = record.get('contractType');
        	                	 outerShell.currentProjectData = retData;
        	 					outerShell.currentContractType = outerShell.currentProjectData
        	 							.getContractType(0);

        	 					if (Helper.isProjectUser() && !Helper.getIsVenueProjectUser()) {
        	 						Helper.showScreen("Batches","Batches","book-icon","project-batches");
        	 					}
        	                 }
            			 }
            		});
            		
        		}*/
            	
            	// setting project id
            	Helper.setProjectId(projectId);
            	var me = this;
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
            	/*var me = this;
            	var readOperationStore = Helper.getReadOperationStore('clientsController/getCurrentClientDetailByClientId',{'clientId' : clientId});
            	
            	readOperationStore.fields = [{name : 'clientId'},{name : 'clientName'},{name : 'clientType'},{name : 'trackingKeySetId'},{name : 'wcomp_type_code'},{name : 'amDept'},
            	{name : 'userIdPrefix'},{name : 'timeCardSow'},{name : 'waiveMp'},{name : 'ignorePremiumOt'},{name : 'clientCoordinatorEmail'},{name : 'clientParentId'},{name : 'producersWeekSow'},{name : 'includeGoldHrsInWeeklyGty'},
            	{name : 'useCostcodeMapping'},{name : 'hideGrossFromProjectUser'},{name : 'startOfProducersWeek'},{name : 'unlockCommercialOccPayRates'},{name : 'eorId'},{name : 'clientBillingPoolId'},{name : 'reportGroupId'},{name : 'diskFormatId'},
            	{name : 'costGroupId'},{name : 'productLineId'},{name : 'wcGroupId'},{name : 'homeVenue'},{name : 'isAutoTimecardRefresh'},{name : 'isUseShowMaint'},{name : 'isSendCheckToClient'},{name : 'checkStubDetail'},
            	{name : 'isNoBillingCutoffs'},{name : 'IS_CALC_FLAT_PERCENT'},{name : 'isAllowEmployeePunch'},{name : 'isForceSuiOnRes'},{name : 'isForceWcOnRes'},{name : 'isForceNoFringeCalc'},{name : 'isNoBillFutaCr'},{name : 'isActive'},
            	{name : 'externalClientId'},{name : 'externalClientIdLen'},{name : 'creditLimit'},,{name : 'creditTerms'},{name : 'createDate'},{name : 'startOfWorkPeriod'},{name : 'deleted'},{name : 'updateCount'},{name : 'userId'},{name : 'updateDatetime'},{name : 'projectCount'},
            	{name : 'wageBasePerClient'},{name : 'fienNumber'},{name : 'invoiceGroupCount'},{name : 'isSickTimeAccrual'}
            	];
            	readOperationStore.load(
            	         function(store, records, success) {
            	             if (success) {
            	                 var record = Ext.decode(records._response.responseText).d;
            	                 if (record) {
            	                	 
            	                	 if (Helper.getEorId() != record.get('eorId')) {
            	                		 Helper.setEorId(result.get('eorId'));
            	                		 var recordIndex = me.getStore('eorComboList').findExact('eorId', record.get('eorId'));
            	                		 //select the eor value from eor header combo then it will fire the select event of eor combo
            	                		 me.lookupReference('headerEorCombo').select(recordIndex);
            	                	 }
            	                	 if (this.lookupReference('headerProjectCombo')) {
            	                		 me.getAllProjectComboList(result.get('clientId'),0);
            	                	 }
            	                	 if (!Helper.getIsAdminApp()) {
            	                		 if (Helper.isClientUser()  && Helper.isProjectUser()) {
                	                		 Helper.showScreen("Projects", "Projects", 'projects-icon', 'client-projects');
                	                	 }
            	                	 }
            	                	 
            	                	 if (record.get('clientType').toUpperCase() == 'VENUE' ) {
            	                		// outerShell.ssnLabel = "EID";
            	                	 }
            	                	 else {
            	                		 //outerShell.ssnLabel = "SSN";
            	                	 }
            	                	
            	                 }
            	             }
            	         });*/
            	
            	var me = this;
        		var currentClientDataStore = Helper.getStoreObject('clientsController/getCurrentClientDetailByClientId','CapsPay.model.client.Clients',{'clientId' : clientId},false);
        		currentClientDataStore.load(function(records, operation,success) {
        			if (success) {
        				if(operation._response.responseText != "" &&  operation._response.responseText != undefined) {
        					 var record = Ext.decode(operation._response.responseText)[0];
        	                 if (record) { 
        	                	 // setting current client data
        	                	 Helper.setCurrentClientData(record);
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
    	                     				//get batch  detail
    	                     				//me.getBatchComboList(projectId,null,null);
    	                     				var batchComboStore =  me.getStore('batchComboList');
    	                                	batchComboStore.getProxy().setExtraParams(
    	                                			{'projectId' : projectId,
    	                                			 'batchStatus' : null,
    	                                			 'batchType' : null
    	                                			});
    	                                	batchComboStore.load(function(records,operation,success) {
    	                                		if (success) {
    	                                			if (records.length > 0) {
    	                                				// storing the batchId
    	        	                     				localStorage.setItem('batchId', batchId);
    	        	                     				Helper.setBatchId(batchId);
    	        	                     				me.lookupReference('headerBatchCombo').setValue(batchId);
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
            	clientStore.getProxy().setExtraParams({
            		'eorId' : eorId,
            		'clientName' : clientName,
            		'clientId' : clientId
            	});
            	clientStore.load(function(records,operation, success) {
            		if (success) {
            			if (clientStore.getCount() == 1) {
            				var selectedRecord = clientStore.getAt(0);
    						var headerClientCombo = me.lookupReference('headerClientCombo');
    						headerClientCombo.select(selectedRecord);
    						headerClientCombo.fireEvent('select',headerClientCombo,selectedRecord);
            			}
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
            	localStorage.setItem('projectId', cmb.getValue());
            	Helper.removeDependentTabItem('isProjectHeaderDependent');
            	//Helper.setProjectId(record.get('projectId'));
            	
            	
            	
            	
            	
            	var batchType = me.lookupReference('headerBatchType');
            	if (!Helper.getIsAdminApp()) {
            		if (cmb.getRawValue() == 'Open Batches') {
            			me.getBatchComboList(me.lookupReference('headerProjectCombo').getValue(),'Open', 'Crew');
    				} else { //  all batches
    					me.getBatchComboList(me.lookupReference('headerProjectCombo').getValue());
    				}
				}
            	
            	Helper.setProjectId(record.get('projectId'));
            	Helper.setContractType(record.get('contractType'));
            	Helper.setTrackingKeySetId(record.get('trackingKeySetId'));
            	me.getTrackingKeyDetail(Helper.getClientId(),Helper.getProjectId());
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
            	//Clear the Batch list store data
				var batchComboStore =  me.getStore('batchComboList');
				batchComboStore.removeAll();
				me.getBatchComboList(me.lookupReference('headerProjectCombo').getValue(),null, null);
				
            	var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
        		var projectTab = Ext.ComponentQuery.query('client-projects');
        		var batchTab = Ext.ComponentQuery.query('project-batches');
            	
            	if (projectTab) {
            		tabPanel.remove(projectTab[0]);
            	}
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
            			/*if (records.length > 0)
            			 me.lookupReference('headerProjectCombo').setValue(projectComboStore.first().data.projectId);*/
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
					me.getBatchComboList(this.lookupReference('headerProjectCombo').getValue(),null, null);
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
					var batchCombo = me.lookupReference('headerBatchCombo');
					// search for batch
                	var batchStore = me.getStore('batchComboList');
                	var recordIndex = batchStore.findExact('batchId', parseInt(batchCombo.getValue()));
                	if(!Helper.getIsAdminApp()) {
                		//me.openTimecardScreen(batchStore, recordIndex, batchCombo);
                	}
				}
			},
			onBatchEnter : function(field, e) {
				var me = this;
                if (e.getKey() == e.ENTER) {
                	// store reset batch id
					localStorage.setItem('batchId', '0');
                	// add code here on enter button click 
                	var batchCombo = this.lookupReference('headerBatchCombo');
                	var regExp = /^\.?\d+$/;
                	if (!regExp.test(batchCombo.getRawValue().trim())) {
                		Helper.showMessage('Information','Please enter valid batch number', null, Ext.MessageBox.INFO);
                		batchCombo.setValue('');
                		return ;
                	}
                	// search for batch
                	var batchStore = this.getStore('batchComboList');
                	var recordIndex = batchStore.findExact('batchId',parseInt(batchCombo.getRawValue()));
                	if (recordIndex >= 0) {
                		/*var batchRecord = batchStore.getAt(recordIndex);
                		var batchId = batchRecord.get('batchId');
                		var batchType = batchRecord.get('batchType');
                		var batchDescriptiton = batchRecord.get('batchDescription');
                		batchCombo.setValue(batchDescriptiton);
                		// get tabPanel object
                		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
                		var batchTab = Ext.ComponentQuery.query('project-batches',tabPanel)[0];
                		//close the batch tab
                		if (batchTab)
                		tabPanel.remove(batchTab);
                		        				        				
        				Helper.showScreen("Timecards", "Timecards", 'timecards-icon', 'batch-timecard');
        				//select  the node
        				var navigationPanel = Ext.ComponentQuery.query('navigationpanel')[0];
        				var navigationStore = navigationPanel.getStore();
        				var recordIndex = navigationStore.findExact( 'text', 'Timecards'); 
        				if (recordIndex >= 0 ) {
        					navigationPanel.getSelectionModel().select(recordIndex);
        				}
        				
        				if (Helper.isClientUser() || Helper.isProjectUser()) {
        					this.removeAllTabs(tabPanel); // No tabs in external-client mode
        				}*/
        				
        				//this.openTimecardScreen(batchStore, recordIndex, batchCombo);
        				
        				
                	} else {
                		me.getBatchDetailByBatchNumber(field.getRawValue(),this.lookupReference('headerEorCombo').getValue(), 0);
                	}
                }
            },
            
            openTimecardScreen : function(batchStore, recordIndex, batchCombo) {
            	var me = this;
            	var batchRecord = batchStore.getAt(recordIndex);
        		var batchId = batchRecord.get('batchId');
        		var batchType = batchRecord.get('batchType');
        		var batchDescriptiton = batchRecord.get('batchDescription');
        		batchCombo.setValue(batchDescriptiton);
        		// get tabPanel object
        		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
        		var batchTab = Ext.ComponentQuery.query('project-batches',tabPanel)[0];
        		//close the batch tab
        		if (batchTab)
        		tabPanel.remove(batchTab);
        		        				        				
				Helper.showScreen("Timecards", "Timecards", 'timecards-icon', 'batch-timecard');
				//select  the node
				var navigationPanel = Ext.ComponentQuery.query('navigationpanel')[0];
				var navigationStore = navigationPanel.getStore();
				var recordIndex = navigationStore.findExact( 'text', 'Timecards'); 
				if (recordIndex >= 0 ) {
					navigationPanel.getSelectionModel().select(recordIndex);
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
            			 'batchType' : batchType
            			});
            	batchComboStore.load(function(records,operation,success) {
            		if (success) {
            			if (batchComboStore.getCount() > 0) {
            				me.lookupReference('headerBatchCombo').setValue(batchComboStore.first().data.batchId);
            				// storing batch id value
            				localStorage.setItem('batchId', batchComboStore.first().data.batchId);
            				localStorage.setItem('batchType', batchComboStore.first().data.batchType); // kamal added
            				Helper.setBatchType(batchComboStore.first().data.batchType); // kamal added
            				/*if (localStorage.getItem('batchId') != '0') {
            					// set batch number
            					me.lookupReference('headerBatchCombo').setValue(localStorage.getItem('batchId'));
	            				// setBatchType all batches
            					me.lookupReference('headerBatchType').setValue(0);
            				} else {
            					me.lookupReference('headerBatchCombo').setValue(batchComboStore.first().data.batchId);
                				// storing batch id value
                				localStorage.setItem('batchId', batchComboStore.first().data.batchId);
            				}*/
            				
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
                			// storing eor value
                			localStorage.setItem('eorId', eorId);
                			//set header combo detail
                			me.setAllHeaderComboDetail(clientId,projectId,batchId);
            			} else {
            				//resetting local storage value
            				me.resetLocalStorageValue();
            				Helper.showMessage('Information', 'The batch you entered does not exist', null, Ext.MessageBox.INFO);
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
					var clientComboStore = this.getStore('clientComboList');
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
							'clientId' : localStorage.getItem('clientId'),
							'clientName'  : localStorage.getItem('clientName')
						});
				clientComboStore.load(function(records, operation, success) {
					if (success) {
						var recordIndex = clientComboStore.findExact( 'clientId', parseInt(localStorage.getItem('clientId'))); 
						if (recordIndex >= 0 ) {
							//select header client
							headerClientCombo.setValue(localStorage.getItem('clientId'));
							//load projects related to clientid
							var projectComboStore =  me.getStore('projectComboList');
							if (localStorage.getItem('projectId') != '0') {
								//load specific project
								projectComboStore.getProxy().setExtraParams({'clientId' : headerClientCombo.getValue(), 'projectId' : localStorage.getItem('projectId')});
				            	projectComboStore.load(function(records,operation,success) {
				            		if (success) {
				            			if (projectComboStore.getCount() > 0) {
				            				//load current tracking key detail,current client data and current project data
											me.getTrackingKeyDetail(localStorage.getItem('clientId'), localStorage.getItem('projectId'));
				            				var recordIndex = projectComboStore.findExact( 'projectId', parseInt(localStorage.getItem('projectId'))); 
											if (recordIndex >= 0 ) {
												headerProjectCombo.setValue(localStorage.getItem('projectId'));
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
				if (isClientClear) {
					this.getStore('clientComboList').removeAll();
					this.lookupReference('headerClientCombo').setValue('');
					localStorage.setItem('clientId', 0);
					localStorage.setItem('clientName', '');
					Helper.setClientId(0);
				}
				if (isProjectClear) {
					this.getStore('projectComboList').removeAll();
					this.lookupReference('headerProjectCombo').setValue('');
					localStorage.setItem('projectId', 0);
					Helper.setProjectId(0);
				}
				if (isBatchClear) {
					this.getStore('batchComboList').removeAll();
					this.lookupReference('headerBatchCombo').setValue('');
					localStorage.setItem('batchId', 0);
					localStorage.setItem('batchType', "");
					Helper.setBatchId(0);
				}
			}
			
			
		});
