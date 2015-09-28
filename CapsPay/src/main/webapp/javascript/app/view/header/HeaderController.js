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
				//remove the dependent pages based upon client selection from tabpanel
				Helper.removeDependentTabItem('isClientHeaderDependent');
				if(!Helper.getIsAdminApp()){
					if (isClientUser()) {
	        			//show recent projects
	        			this.getProjectList(this.lookupReference('headerClientCombo').getValue(), null);
	        		} else {
	        			//show all projects
	        			this.getProjectList(this.lookupReference('headerClientCombo').getValue(), Helper.getProjectId());
	        		}
				}
				
			},
			onClientEnter :  function(field, e){
                if (e.getKey() == e.ENTER) {
                	// add code here on enter button 
                	this.closeClientTabs();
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
            	this.getProjectList();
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
                			this.getTrackingKeyDetail();
                		} else {
                			//fetches just client data
                			this.getCurrentClientDetail();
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
            	//fetch current client data
            	this.getCurrentClientDetail(clientId);
            	//fetch current project data
            	this.getCurrentProjectDetail(projectId)
            	
            	if (Helper.getTrackingKeySetId() != this.trackingKeySetId) {
            		this.getCurrentTrackingSetDetail(this.currentTrackingKeySetId);
        		}
            },
            
            getCurrentTrackingSetDetail : function(trackingKeySetId){
            	if ((this.trackingKeySetId.length() > 0)) {
            		var me = this;
            		//xml file getOneSuTrackingKeySetList
            		var readOperationStore = Helper.getReadOperationStore('trackingKeySetController/getCurrentTrackingKeySetDetailByTrackingKeySetId',{'trackingKeySetId' : trackingKeySetId});
            		readOperationStore.load(function(store, records, success){
            			 if (success) {
        	            	 debugger;
        	                 var record = Ext.decode(records.response.responseText).d;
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
            	//this.projectId // reprensenting the curren tproject id
            	//Helper.getProjectId() // representing savedprojectid
            	if ((this.projectId.length() > 0) && (Helper.getProjectId() != this.projectId)) {
            		Helper.getProjectId(this.projectId)
            		var me = this;
            		var readOperationStore = Helper.getReadOperationStore('projectController/getCurrentProjectDetailByProjectId',{'projectId' : projectId});
            		readOperationStore.load(function(store, records, success){
            			 if (success) {
        	            	 debugger;
        	                 var record = Ext.decode(records.response.responseText).d;
        	                 if(record){
        	                	 this.contractType = record.get('contractType');
        	                	/* outerShell.currentProjectData = retData;
        	 					outerShell.currentContractType = outerShell.currentProjectData
        	 							.getContractType(0);*/

        	 					if (Helper.getIsProjectUser() && !Helper.getIsVenueProjectUser()) {
        	 						Helper.showScreen("Batches","Batches","book-icon","project-batches");
        	 					}
        	                 }
            			 }
            		});
            		
        			/*savedIdProject = currentIdProject;
        			ClProjectData data = new ClProjectData();
        			data.setSessionId(this.sessionId);
        			data.setUpdateUser("" + this.loginData.getIdUser(), 0);
        			data.setIdclient(currentIdClient, 0);
        			data.setIdReadOneProject(currentIdProject);
        			FetchSQLServiceAsync sqlService = (FetchSQLServiceAsync) GWT
        			.create(FetchSQLService.class);
        			ServiceDefTarget target = (ServiceDefTarget) sqlService;
        			String relativeUrl = GWT.getModuleBaseURL() + "servlet/fetchSQL";
        			target.setServiceEntryPoint(relativeUrl);
        			sqlService.fetchClProjectData(data, new FetchClProjectOneCallback(this));
*/
        		}
            },
            
            getCurrentClientDetail : function(clientId){
            	var me = this;
            	var readOperationStore = Helper.getReadOperationStore('clientsController/getCurrentClientDetailByClientId',{'clientId' : clientId});
            	readOperationStore.load(
            	         function(store, records, success) {
            	             if (success) {
            	            	 debugger;
            	                 var record = Ext.decode(records.response.responseText).d;
            	                 if(record){
            	                	 
            	                	 if(Helper.getEorId() != record.get('eorId')){
            	                		 Helper.setEorId(result.get('eorId'));
            	                		 var recordIndex = me.getStore('eorComboList').findExact('eorId', record.get('eorId'));
            	                		 //select the eor value from eor header combo then it will fire the select event of eor combo
            	                		 me.lookupReference('headerEorCombo').select(recordIndex);
            	                	 }
            	                	 if(this.lookupReference('headerProjectCombo')){
            	                		 me.getProjectList(result.get('clientId'),0);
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
            			debugger;
            		}
            		
            	});
            },
			// Project Selection Code
            onProjectSelect : function(cmb, record, eOpts) {
            	if(!Helper.getIsAdminApp()){
            		if(cmb.getRawValue() == 'Open Batches'){
    					this.getBatchList(this.lookupReference('headerProjectCombo').getValue(),'Open', batchType);
    				} else { //  all batches
    					this.getBatchList(this.lookupReference('headerProjectCombo').getValue(),null, null);
    				}
				}
            	
            	this.currentProjectId = record.get('projectId');
            	this.currentProjectName = record.get('projectName');
            	this.trackingKeySetId = record.get('trackingKeySetId');
            	this.contractType = record.get('contractType');
            	this.currentProjectId = record.get('projectId');
            	
            	Helper.setProjectId(this.currentProjectId);
            	Helper.setContractType(this.currentContractType);
            	Helper.setTrackingKeySetId(this.trackingKeySetId);
            	this.getTrackingKeyDetail(Helper.getClientId(),Helper.getProjectId());
            	this.closeProjectTabs();
            	
            	Helper.setBatchId(null);
            	Helper.setBatchType(null);
            	/*idproject = record.getAsString("idproject");
				projName = record.getAsString("projName");
				idtrackingKeySet = record.getAsString("idtrackingKeySet");
				contractType = record.getAsString("contractType");
				outerShell.currentIdTrackingKeySet = idtrackingKeySet;
				outerShell.currentIdProject = idproject;
				outerShell.currentContractType = contractType;
				outerShell.fetchTrackingKeyData();
				outerShell.closeProjectTabs();

				long DURATION = 1000 * 60 * 60 * 48; //remember cookies for 48 hours
				Date expires = new Date(System.currentTimeMillis() + DURATION);
				Cookies.setCookie("zh_proj", "00"+idproject, expires, null, "/", false);

				Cookies.removeCookie("zh_batch","/");
				outerShell.currentIdBatch = "";
				outerShell.currentBatchType = "";*/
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
				this.getBatchList(this.lookupReference('headerProjectCombo').getValue(),null, null);
				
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
            
            getProjectList : function(clientId, projectId){
            	var projectComboStore =  this.getStore('projectComboList');
            	projectComboStore.getProxy().setExtraParams(
            			{'clientId' : clientId,
            			 'projectId' : projectId
            			});
            	projectComboStore.load(function(records,operation,success){
            		if(success){
            			if(records.length > 0)
            			this.lookupReference('headerProjectCombo').setValue(projectComboStore.first().data.projectId);
            		}
            	});
            },
			// Batch type Selection Code
            onBatchTypeSelect : function(cmb, record, eOpts) {
				if(cmb.getRawValue() == 'Open Batches'){
					this.getBatchList(this.lookupReference('headerProjectCombo').getValue(),'Open', batchType);
				} else { //  all batches
					this.getBatchList(this.lookupReference('headerProjectCombo').getValue(),null, null);
				}
			},
			// Batch Value Change Code
			onBatchSelect : function(cmb, record, eOpts) {
				if(record){
					var batchCombo = this.lookupReference('headerBatchCombo');
					// search for batch
                	var batchStore = this.getStore('batchComboList');
                	var recordIndex = batchStore.findExact('batchId', parseInt(batchCombo.getValue()));
					this.openTimecardScreen(batchStore, recordIndex, batchCombo);
				}
			},
			onBatchEnter : function(field, e){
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
                		this.getBatchDetailByBatchNumber(field.getRawValue(),this.lookupReference('headerEorCombo').getValue(), Helper.getClientId());
                	}
                }
            },
            
            openTimecardScreen : function(){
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
            getBatchList : function(projectId ,batchStatus, batchType ){
            	var batchComboStore =  this.getStore('batchComboList');
            	batchComboStore.getProxy().setExtraParams(
            			{'projectId' : projectId,
            			 'batchStatus' : batchStatus,
            			 'batchType' : batchType
            			});
            	batchComboStore.load(function(records,operation,success){
            		if(success){
            			if(records.length > 0)
            			this.lookupReference('headerBatchCombo').setValue(batchComboStore.first().data.batchId);
            		}
            	});
            },
            getBatchDetailByBatchNumber : function(batchId, eorId, clientId){
            	var readOperationStore = Helper.getReadOperationStore('batchController/getBatchDetailByBatchNumber',{'batchId' : batchId, 'eorId' : eorId, 'clientId' : clientId});
            	readOperationStore.load(
            	         function(store, records, success) {
            	             if (success) {
            	            	 debugger;
            	                 var result = Ext.decode(records.response.responseText).d;
            	             }
            	         });
            },
            afterAppHeaderViewRender : function(){
            	
            	if (!Helper.getIsClientUser() || Helper.getIsVenueClient()) {
            		this.lookupReference('headerBatchType').hide();
        		}
            	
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
					//populate the client combo based upon eor selection in header section
					var clientComboStore = this.getStore('clientComboList');
					Helper.getStoreRecordsBasedUponId(clientComboStore,eorCombo);
				}

			}
		});
