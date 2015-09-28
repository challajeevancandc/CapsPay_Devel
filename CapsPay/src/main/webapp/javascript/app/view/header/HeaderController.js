/*
 * Header Section view controller
 */
Ext.define('CapsPay.view.header.HeaderController',
		{
			extend : 'Ext.app.ViewController',
			alias : 'controller.headerctrl',
			
			currentEorId : null,
			currentClientId : null,
			currentProjectId : null,
			currentContractType : null,
			currentTrackingKeySetId : null,
			currentBatchType : null,
			currentClientEmployeeId : null,
			currentEmployeeLastName : null,
			currentProjectEmployeeId : null,
			currentContractType : null,
			currentCheckNumber : null,
			trackingKeyData : {},
			currentClientData : {},
			currentProjectData : {},
			currentWorkBatchPage : null,
			externalUse : true,
			
			// Log off button code
			onLogOffBtnClick : function(btn, event, eOpts) {
				// remove the main view to the viewport
				var mainView = Ext.ComponentQuery.query('app-main')[0];
				mainView.destroy();
				// clear the session storage
				sessionStorage.removeItem("CapsPayLoggedIn");
				// Open login window
				Ext.widget('login');
			},
			// Help button code
			onHelpBtnClick : function(btn, event, eOpts) {
				Ext.Msg.alert('Help', btn.getText());
			},
			
			// Eor Selection Code
			onEorSelection : function(cmb, record, eOpts) {
				//remove the dependent pages based upon Eor selection from tabpanel
				Helper.removeDependentTabItem('isEorHeaderDependent');
				//populate the client header combo based upon eor selection in header section
				var headerClientComboStore = this.getStore('clientComboList');
				Helper.getStoreRecordsBasedUponId(headerClientComboStore,cmb);
				//clear the project store data
				var projectComboStore =  this.getStore('projectComboList');
				projectComboStore.removeAll();
				//Clear the Batch list store data
				var batchComboStore =  this.getStore('batchComboList');
				batchComboStore.removeAll();
			},
			// Client Selection Code
			onClientSelect : function(cmb, record, eOpts) {
				debugger;
				//remove the dependent pages based upon client selection from tabpanel
				Helper.removeDependentTabItem('isClientHeaderDependent');
				Helper.setClientId(record.get('clientId'));
				/*if(!Helper.getIsAdminApp()){
					if (Helper.getIsClientUser()) {
	        			//show recent projects
	        			this.getRecentProjectComboListByClientId(this.lookupReference('headerClientCombo').getValue());
	        		} else {
	        			//show all projects
	        			this.getAllProjectComboList(this.lookupReference('headerClientCombo').getValue(), Helper.getProjectId());
	        		}
				}*/
				
				//show all projects
    			this.getAllProjectComboList(this.lookupReference('headerClientCombo').getValue(), Helper.getProjectId());
				
			},
			onClientEnter :  function(field, e){
                if (e.getKey() == e.ENTER) {
                	// add code here on enter button 
                	this.closeClientTabs();
                	Helper.setClientId(0);
                	/*outerShell.searchClientName = getRawValue();
					clientName = "";
					outerShell.currentIdClient = "";
					outerShell.closeClientTabs();
					long DURATION = 1000 * 60 * 60 * 96; //remember cookies for 96 hours
					Date expires = new Date(System.currentTimeMillis() + DURATION);
					Cookies.setCookie("zh_clientName", outerShell.searchClientName, expires, null, "/", false);
					Cookies.removeCookie("zh_client","/");*/
					this.refreshClientList();	
                }
            },
            
            closeClientTabs : function(){
            	this.currentProjectId = null;
            	this.currentBatchId = null;
            	this.currentContractType = null;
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
        		var batchTab = Ext.ComponentQuery.query('project-batches')
            	if(clientTab){
            		tabPanel.remove(clientTab[0]);
            	}
            	if(projectTab){
            		tabPanel.remove(projectTab[0]);
            	}
            	if(batchTab){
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
            
            refreshClientList : function(){
        		var eorCombo = this.lookupReference('headerEorCombo');
            	var clientCombo = this.lookupReference('headerClientCombo');
            	if(Helper.getClientId() > 0){
            		//if user locked to one client, don't fetch data
            		var clientStore = this.getStore('clientComboList');
            		//remove the dependent pages based upon client selection from tabpanel
    				Helper.removeDependentTabItem('isClientHeaderDependent');
    				
    				// search for client name in existing store data if not find then make remote method call to feth client list
                	var recordIndex = clientStore.findExact('clientName',clientCombo.getRawValue(), 0, true, false, false);
                	if(recordIndex >= 0){
                		clientStore.sort('clientName', 'Asc');
                		var record = clientStore.getAt(recordIndex);
                		clientCombo.setValue(record.get('clientId'));
                		if(Helper.getProjectId() > 0){
                			//fetches both client and project data
                			this.getTrackingKeyDetail(Helper.getClientId(), Helper.getProjectId());
                		} else {
                			//fetches just client data
                			this.getCurrentClientDetail(Helper.getClientId());
                		}
                	}
                	else {
                		this.getClientList(eorCombo.getValue(),'', 0);
                	}
            	} else {
            		if(Helper.getEorId() > 0){
            			this.getClientList(eorCombo.getValue(), clientCombo.getRawValue(), clientCombo.getValue());
            		}
            	}
            },
            
            getTrackingKeyDetail : function(clientId,projectId){
            	debugger;
            	//fetch current client data
            	//this.getCurrentClientDetail(clientId);
            	//fetch current project data
            	this.getCurrentProjectDetail(projectId)
            	
            	/*if (Helper.getTrackingKeySetId() != this.currentTrackingKeySetId) {
            		this.getCurrentTrackingSetDetail(this.currentTrackingKeySetId);
        		}*/
            },
            
            getCurrentTrackingSetDetail : function(trackingKeySetId){
            	if ((this.currentTrackingKeySetId.length() > 0)) {
            		var me = this;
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
            		
            		readOperationStore.load(function(store, records, success){
            			 if (success) {
        	            	 debugger;
        	                 var record = Ext.decode(records._response.responseText).d;
        	                 if(record){
        	                	// page.trackingKeyData = retData;
        	         			//page.savedIdTrackingKeySet = page.currentIdTrackingKeySet;
        	                	 Helper.setTrackingKeySetId(this.currentTrackingKeySetId);
        	                 }
            			 }
            		});
            }
            },
            
            getCurrentProjectDetail : function(projectId){
            	debugger;
            	//this.projectId // reprensenting the curren tproject id
            	//Helper.getProjectId() // representing savedprojectid
            	if ((this.currentProjectId.toString().length > 0) && (Helper.getProjectId() != this.currentProjectId)) {
            		Helper.getProjectId(this.currentProjectId)
            		var currentProjectDetailStore = this.getStore('currentProjectDetailList');
            		currentProjectDetailStore.getProxy().setExtraParams({'projectId' : projectId});
            		currentProjectDetailStore.load(function(store,records,success){
            			if(success){
            				debugger;
            			}
            		});
            		
            		/*Helper.getProjectId(this.currentProjectId)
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
            		readOperationStore.load(function(store, records, success){
            			 if (success) {
        	            	 debugger;
        	                 var record = Ext.decode(records._response.responseText).d;
        	                 if(record){
        	                	 this.contractType = record.get('contractType');
        	                	 outerShell.currentProjectData = retData;
        	 					outerShell.currentContractType = outerShell.currentProjectData
        	 							.getContractType(0);

        	 					if (Helper.getIsProjectUser() && !Helper.getIsVenueProjectUser()) {
        	 						Helper.showScreen("Batches","Batches","book-icon","project-batches");
        	 					}
        	                 }
            			 }
            		});*/
            		
        		}
            },
            
            getCurrentClientDetail : function(clientId){
            	debugger;
            	var me = this;
/*            	var readOperationStore = Helper.getReadOperationStore('clientsController/getCurrentClientDetailByClientId',{'clientId' : clientId});
            	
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
            	            	 debugger;
            	                 var record = Ext.decode(records._response.responseText).d;
            	                 if(record){
            	                	 
            	                	 if(Helper.getEorId() != record.get('eorId')){
            	                		 Helper.setEorId(result.get('eorId'));
            	                		 var recordIndex = me.getStore('eorComboList').findExact('eorId', record.get('eorId'));
            	                		 //select the eor value from eor header combo then it will fire the select event of eor combo
            	                		 me.lookupReference('headerEorCombo').select(recordIndex);
            	                	 }
            	                	 if(this.lookupReference('headerProjectCombo')){
            	                		 me.getAllProjectComboList(result.get('clientId'),0);
            	                	 }
            	                	 if(!Helper.getIsAdminApp()){
            	                		 if(Helper.getIsClientUser()  && Helper.getIsProjectUser()){
                	                		 Helper.showScreen("Projects", "Projects", 'projects-icon', 'client-projects');
                	                	 }
            	                	 }
            	                	 
            	                	 if(record.get('clientType').toUpperCase() == 'VENUE' ){
            	                		// outerShell.ssnLabel = "EID";
            	                	 }
            	                	 else {
            	                		 //outerShell.ssnLabel = "SSN";
            	                	 }
            	                	
            	                 }
            	             }
            	         });*/
            	
            	var clientDetailStore = this.getStore('currentClientDetailByClientId');
            	clientDetailStore.getProxy().setExtraParams({'clientId' : clientId});
            	clientDetailStore.load(function(store,records,success){
            		if(success){
            			debugger;
            			if(store.length > 0){
            				//set client name
            				this.getStore('clientComboList').loadData(store[0]);
            				me.lookupReference('headerClientCombo').setValue(clientId);
            				//load projects related to client
            				 if(this.lookupReference('headerProjectCombo')){
    	                		// me.getAllProjectComboList(store[0].get('clientId'),0);
    	                		 var projectComboStore =  this.getStore('projectComboList');
    	                     	projectComboStore.getProxy().setExtraParams({'clientId' : store[0].get('clientId'),'projectId' : 0});
    	                     	projectComboStore.load(function(records,operation,success){
    	                     		if(success){
    	                     			if(records.length > 0){
    	                     				debugger;
    	                     			}
    	                     		}
    	                     	});
    	                	 }
            			}
            			
            			
            			
            		}
            	});
            },
            
           setAllHeaderComboDetail : function(clientId,projectId,batchId){
            	debugger;
            	var me = this;
            	var clientDetailStore = this.getStore('currentClientDetailByClientId');
            	clientDetailStore.getProxy().setExtraParams({'clientId' : clientId});
            	clientDetailStore.load(function(store,records,success){
            		if(success){
            			debugger;
            			if(store.length > 0){
            				//set client name
            				me.getStore('clientComboList').loadData(store[0]);
            				me.lookupReference('headerClientCombo').setValue(clientId);
            				//load projects related to client
            				 if(me.lookupReference('headerProjectCombo')){
    	                		// me.getAllProjectComboList(store[0].get('clientId'),0);
    	                		 var projectComboStore =  this.getStore('projectComboList');
    	                     	projectComboStore.getProxy().setExtraParams({'clientId' : store[0].get('clientId'),'projectId' : 0});
    	                     	projectComboStore.load(function(records,operation,success){
    	                     		if(success){
    	                     			if(records.length > 0){
    	                     				debugger;
    	                     				me.lookupReference('headerProjectCombo').setValue(projectId);
    	                     				//get batch  detail
    	                     				//me.getBatchComboList(projectId,null,null);
    	                     				var batchComboStore =  me.getStore('batchComboList');
    	                                	batchComboStore.getProxy().setExtraParams(
    	                                			{'projectId' : projectId,
    	                                			 'batchStatus' : null,
    	                                			 'batchType' : null
    	                                			});
    	                                	batchComboStore.load(function(records,operation,success){
    	                                		if(success){
    	                                			debugger;
    	                                			if(records.length > 0)
    	                                				me.lookupReference('headerBatchCombo').setValue(batchId);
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
            
            getClientList : function(eorId,clientName, clientId){
            	var clientStore = this.getStore('clientComboList');
            	clientStore.getProxy().setExtraParams({
            		'eorId' : eorId,
            		'clientName' : clientName,
            		'clientId' : clientId
            	});
            	clientStore.load(function(records,operation, success){
            		if(success){
            		}
            		
            	});
            },
			// Project Selection Code
            onProjectSelect : function(cmb, record, eOpts) {
            	debugger;
            	/*if(!Helper.getIsAdminApp()){
            		if(cmb.getRawValue() == 'Open Batches'){
    					this.getBatchComboList(this.lookupReference('headerProjectCombo').getValue(),'Open', batchType);
    				} else { //  all batches
    					this.getBatchComboList(this.lookupReference('headerProjectCombo').getValue(),null, null);
    				}
				}
            	
            	this.currentProjectId = record.get('projectId');
            	this.currentProjectName = record.get('projectName');
            	this.currentTrackingKeySetId = record.get('trackingKeySetId');
            	this.contractType = record.get('contractType');
            	this.currentProjectId = record.get('projectId');
            	
            	Helper.setProjectId(this.currentProjectId);
            	Helper.setContractType(this.currentContractType);
            	Helper.setTrackingKeySetId(this.currentTrackingKeySetId);
            	this.getTrackingKeyDetail(Helper.getClientId(),Helper.getProjectId());
            	this.closeProjectTabs();
            	
            	Helper.setBatchId(null);
            	Helper.setBatchType(null);*/
            	
            	if(cmb.getRawValue() == 'Open Batches'){
					this.getBatchComboList(this.lookupReference('headerProjectCombo').getValue(),'Open', batchType);
				} else { //  all batches
					this.getBatchComboList(this.lookupReference('headerProjectCombo').getValue());
				}
			},
			onProjectEnter :  function(field, e){
                if (e.getKey() == e.ENTER) {
                	// add code here on enter button 
                }
            },
            
            closeProjectTabs : function(){
            	this.currentBatchId = null;
            	//Clear the Batch list store data
				var batchComboStore =  this.getStore('batchComboList');
				batchComboStore.removeAll();
				this.getBatchComboList(this.lookupReference('headerProjectCombo').getValue(),null, null);
				
            	var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
        		var projectTab = Ext.ComponentQuery.query('client-projects');
        		var batchTab = Ext.ComponentQuery.query('project-batches')
            	
            	if(projectTab){
            		tabPanel.remove(projectTab[0]);
            	}
            	if(batchTab){
            		tabPanel.remove(batchTab[0]);
            	}
            	/*currentIdBatch = "";
        		batchChanger.wipe();
        		batchChanger.refreshList();
        		Component[] items = centerPanel.getItems();
        		for (int i = 0; i < items.length; i++) {
        			Panel panel = (Panel) items[i];
        			BWPanel temp = (BWPanel) panel;
        			if (temp.isProjectPanel()
        			|| temp.isBatchPanel()) {
        				if (panel.isClosable()) {
        					centerPanel.remove(panel);
        				} else {
        					temp.clearAll();
        				}
        			}
        		}*/
            },
            
            getAllProjectComboList : function(clientId, projectId){
            	var me = this;
            	var projectComboStore =  this.getStore('projectComboList');
            	projectComboStore.getProxy().setExtraParams({'clientId' : clientId,'projectId' : projectId});
            	projectComboStore.load(function(records,operation,success){
            		if(success){
            			/*if(records.length > 0)
            			 me.lookupReference('headerProjectCombo').setValue(projectComboStore.first().data.projectId);*/
            		}
            	});
            },
            
            getRecentProjectComboListByClientId : function(clientId){
            	var projectComboStore =  this.getStore('projectComboList');
            	projectComboStore.getProxy().setExtraParams({'clientId' : clientId});
        		projectComboStore.getProxy().url = 'projectController/getRecentProjectComboListByClientId';
            	projectComboStore.load(function(records,operation,success){
            		if(success){
            			if(records.length > 0)
            			this.lookupReference('headerProjectCombo').setValue(projectComboStore.first().data.projectId);
            		}
            	});
            },
			// Batch type Selection Code
            onBatchTypeSelect : function(cmb, record, eOpts) {
            	debugger;
				if(cmb.getRawValue() == 'Open Batches'){
					this.getBatchComboList(this.lookupReference('headerProjectCombo').getValue(),'Open', 'Crew'); //batchType
				} else { //  all batches
					this.getBatchComboList(this.lookupReference('headerProjectCombo').getValue(),null, null);
				}
			},
			// Batch Value Change Code
			onBatchSelect : function(cmb, record, eOpts) {
				if(record){
					debugger;
					var batchCombo = this.lookupReference('headerBatchCombo');
					// search for batch
                	var batchStore = this.getStore('batchComboList');
                	var recordIndex = batchStore.findExact('batchId', parseInt(batchCombo.getValue()));
					this.openTimecardScreen(batchStore, recordIndex, batchCombo);
				}
			},
			onBatchEnter : function(field, e){
				debugger;
                if (e.getKey() == e.ENTER) {
                	// add code here on enter button click 
                	var batchCombo = this.lookupReference('headerBatchCombo');
                	var regExp = /^\.?\d+$/;
                	if(!regExp.test(batchCombo.getRawValue().trim())){
                		Helper.showMessage('Information','Please enter valid batch number', null, Ext.MessageBox.INFO);
                		batchCombo.setValue('');
                		return ;
                	}
                	// search for batch
                	var batchStore = this.getStore('batchComboList');
                	var recordIndex = batchStore.findExact('batchId',parseInt(batchCombo.getRawValue()));
                	if(recordIndex >= 0){
                		/*var batchRecord = batchStore.getAt(recordIndex);
                		var batchId = batchRecord.get('batchId');
                		var batchType = batchRecord.get('batchType');
                		var batchDescriptiton = batchRecord.get('batchDescription');
                		batchCombo.setValue(batchDescriptiton);
                		// get tabPanel object
                		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
                		var batchTab = Ext.ComponentQuery.query('project-batches',tabPanel)[0];
                		//close the batch tab
                		if(batchTab)
                		tabPanel.remove(batchTab);
                		        				        				
        				Helper.showScreen("Timecards", "Timecards", 'timecards-icon', 'batch-timecard');
        				//select  the node
        				var navigationPanel = Ext.ComponentQuery.query('navigationpanel')[0];
        				var navigationStore = navigationPanel.getStore();
        				var recordIndex = navigationStore.findIndex( 'text', 'Timecards'); 
        				if(recordIndex >= 0 ){
        					navigationPanel.getSelectionModel().select(recordIndex);
        				}
        				
        				if (Helper.getIsClientUser() || Helper.getIsProjectUser()) {
        					this.removeAllTabs(tabPanel); // No tabs in external-client mode
        				}*/
        				
        				this.openTimecardScreen(batchStore, recordIndex, batchCombo);
        				
        				
                	} else {
                		this.getBatchDetailByBatchNumber(field.getRawValue(),this.lookupReference('headerEorCombo').getValue(), 0);
                	}
                }
            },
            
            openTimecardScreen : function(batchStore, recordIndex, batchCombo){
            	debugger;
            	var batchRecord = batchStore.getAt(recordIndex);
        		var batchId = batchRecord.get('batchId');
        		var batchType = batchRecord.get('batchType');
        		var batchDescriptiton = batchRecord.get('batchDescription');
        		batchCombo.setValue(batchDescriptiton);
        		// get tabPanel object
        		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
        		var batchTab = Ext.ComponentQuery.query('project-batches',tabPanel)[0];
        		//close the batch tab
        		if(batchTab)
        		tabPanel.remove(batchTab);
        		        				        				
				Helper.showScreen("Timecards", "Timecards", 'timecards-icon', 'batch-timecard');
				//select  the node
				var navigationPanel = Ext.ComponentQuery.query('navigationpanel')[0];
				var navigationStore = navigationPanel.getStore();
				var recordIndex = navigationStore.findIndex( 'text', 'Timecards'); 
				if(recordIndex >= 0 ){
					navigationPanel.getSelectionModel().select(recordIndex);
				}
				
				if (Helper.getIsClientUser() || Helper.getIsProjectUser()) {
					this.removeAllTabs(tabPanel); // No tabs in external-client mode
				}
            },
            
            removeAllTabs : function(tabPanel){
            	for(var i = 0; i <=  tabPanel.items.length; i++){
            		tabPanel.remove(tabPanel.items[i]);
            	}
            },
            
            // code to get the all batches and open batches
            getBatchComboList : function(projectId ,batchStatus, batchType ){
            	var me = this;
            	var batchComboStore =  this.getStore('batchComboList');
            	batchComboStore.getProxy().setExtraParams(
            			{'projectId' : projectId,
            			 'batchStatus' : batchStatus,
            			 'batchType' : batchType
            			});
            	batchComboStore.load(function(records,operation,success){
            		if(success){
            			if(records.length > 0)
            				me.lookupReference('headerBatchCombo').setValue(batchComboStore.first().data.batchId);
            		}
            	});
            },
            getBatchDetailByBatchNumber : function(batchId, eorId, clientId){
            	var me = this;
            	/*var readOperationStore = Helper.getReadOperationStore('batchController/getBatchDetailByBatchNumber',{'batchId' : batchId, 'eorId' : eorId, 'clientId' : clientId});
            	readOperationStore.setFields([{name : 'clientId'},{name : 'clientName'},{name : 'projectId'},{name : 'batchId'},{name : 'eorId'},{name : 'batchType'},
             	                             {name : 'batchDescription'},{name : 'deleted'},{name : 'updateCount'},{name : 'updateUser'}]);
            	
            	readOperationStore.load(
            	         function(store, records, success) {
            	             if (success) {
            	            	 debugger;
            	                 var result = Ext.decode(records._response.responseText).d;
            	             }
            	         });*/
            	
            	var batchDetailStore = this.getStore('batchDetailByBatchNumber');
            	batchDetailStore.getProxy().setExtraParams({'batchId' : batchId, 'eorId' : eorId, 'clientId' : clientId});
            	batchDetailStore.load(function(store,records,success){
            		if(success){
            			debugger;
            			if(store.length > 0)
            			var batchId = store[0].get('batchId');
            			var eorId = store[0].get('eorId');
            			var projectId = store[0].get('projectId');
            			var clientId = store[0].get('clientId');
            			//set eor id
            			me.lookupReference('headerEorCombo').setValue(eorId);
            			//set header combo detail
            			me.setAllHeaderComboDetail(clientId,projectId,batchId);
            			
            		}
            	});
            	
            },
            afterAppHeaderViewRender : function(){
            	
            	/*if (!Helper.getIsClientUser() || Helper.getIsVenueClient()) {
            		this.lookupReference('headerBatchType').hide();
        		}*/
            	
            	/*if (Helper.getIsVenueClient()) {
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
				if(store.getCount() > 0){
					// setting the EOR COMBO default value(header section) on
					// initialization of view model(header view model)
					var eorCombo = this.lookupReference('headerEorCombo');
					eorCombo.setValue(store.first().data.eorId);
					Helper.setEorId(eorCombo.getValue());
					//populate the client combo based upon eor selection in header section
					var clientComboStore = this.getStore('clientComboList');
					Helper.getStoreRecordsBasedUponId(clientComboStore,eorCombo);
				}

			}
		});
