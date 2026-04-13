/**
 * This singleton class is used to provide some variable value throughout application like global variable
 * 
 * @author kshahu
 */

Ext.define('CapsPay.util.Helper', {
	alternateClassName : 'Helper',
	singleton : true,
	requires : ['Ext.grid.filters.Filters', 'Ext.form.FieldContainer', 'Ext.form.field.Text'],
	// mixins: ['CapsPay.view.routing.Routes'],
	/* add all constants here */
	SAVED_MSG : "Saved successfully.",
	DELETED_MSG : "Deleted successfully.",
	UPDATED_MSG : "Updated successfully.",
	CREATE_OPERATION : "create",
	UPDATE_OPERATION : 'update',
	DELETE_OPERATION : "delete",
	DUPLICATE_OPERATION : "duplicate",
	COPY_OPERATION : "copy",
	SAVING_MSG : "Saving...",
	UPDATING_MSG : 'Updating...',
	DELETING_MSG : "Deleting...",
	CURRENT_YEAR: '',
	SHOW_LOGGERS: false,
	/* end */

	config : {
		servicePath : 'resources/data/',
		servicePrefixUrl : 'http://localhost:9090/CapsPay/',
		defaultDateFormat : 'Y-m-d',
		defaultDateTimeFormat : 'Y-m-d h:i:s',
		defaultCurrencySymbol : '$',
		defaultCulture : 'en-us',
		defaultCountry : 'USA',
		defaultPageSize : 20,
		appLogo : 'resources/images/CapsLogo.png',
		loginUserId : null,
		externalUse : true,
		currentClientData : null,
		currentProjectData : null,
		currentBatchData : null,
		currentTrackingKeyData : null,
		loginData : {},
		// variable is used as global
		eorId : 0,
		clientId : 0,
		projectId : 0,
		batchId : 0,
		updateUser : 0,
		batchType : null,
		trackingKeySetId : 0,
		contractType : '',
		timecardType : null,
		// isVenueClient : false,
		isAdminApp : true,
		timecardSearchEorEmployee : "",
		// this is used to toauto refresh the timecards screen on compute - make it true
		computeFlag : false

	},
	constructor : function(config) {
		this.initConfig(config);
		var currDate = new Date();
		this.CURRENT_YEAR = currDate.getFullYear();
	},

	/*
	 * returns true if the batch type is set to 'Accr-Payout'
	 */
	isAccrualPayoutBatch : function(batchType) {
		var isAccrualPayoutBatch = false;
		if ((batchType != null) && (batchType.length > 0) && (batchType.toUpperCase() == "ACCR-PAYOUT")) {
			isAccrualPayoutBatch = true;
		}
		return isAccrualPayoutBatch;
	},

	/**
	 * Checks if the gross should be hidden
	 * 
	 * @return true, if the user is a project user and gross should be hidden for a project user
	 */

	isHideGross : function() {
		// var currentClientData = Helper.getCurrentClientData();
		var clientCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var hideGrossFromProjectUser = 0;
		var isHideGross = false;
		if (clientCombo) {
			var clientRecord = clientCombo.getSelectedRecord();
			if (clientRecord) {
				hideGrossFromProjectUser = clientRecord.get('hideGrossFromProjectUser');
			}
		}
		/*
		 * if ((currentClientData != null) && (currentClientData.hideGrossFromProjectUser != null) && (currentClientData.hideGrossFromProjectUser == "1") && (Helper.isProjectUser())) { isHideGross = true; }
		 */
		if ((hideGrossFromProjectUser != null) && (hideGrossFromProjectUser == "1") && (Helper.isProjectUser())) {
			isHideGross = true;
		}
		return isHideGross;
	},

	/*
	 * returns a string to indicate the user type <ul> <li> I - internal user <li> C - client user <li> P - project user </ul>
	 */
	getUserType : function() {
		var type = "I";
		if (Helper.isProjectUser()) {
			type = "P";
		} else {
			if (Helper.isClientUser()) {
				type = "C";
			}
		}
		return type;
	},

	/**
	 * Code to check client type
	 * 
	 */
	getClientType : function() {
		var clientCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientType = "";
		if (clientCombo) {
			var clientRecord = clientCombo.getSelectedRecord();
			if (clientRecord) {
				clientType = clientRecord.get('clientType');
			}
		}
		return clientType;// Helper.getCurrentClientData().clientType;
	},

	/**
	 * Code to check project type
	 * 
	 */
	getProjectType : function() {
		var projectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var projectType = "";
		if (projectCombo) {
			var projectRecord = projectCombo.getSelectedRecord();
			if (projectRecord) {
				projectType = projectRecord.get('contractType');
			}
		}
		return projectType;// Helper.getCurrentClientData().clientType;
	},

	/**
	 * Checks if is a venue/project user.
	 * 
	 * @return true, if is venue/project user
	 */
	isVenueProjectUser : function(clientType, timecardType, userType) {
		return ((Helper.isVenue(clientType, timecardType) && ("P" == userType)) ? true : false);
	},

	/*
	 * returns true if the project type is set to 'venue'
	 */
	isVenueClient : function() {
		var isVenueClient = false;
		/*
		 * var clientCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0]; var clientType = ""; if(clientCombo) { var clientRecord = clientCombo.getSelectedRecord(); if(clientRecord) { clientType = clientRecord.get('clientType'); } }
		 * 
		 */
		if ((Helper.getCurrentClientData() != null) && (Helper.getCurrentClientData().clientType != null) && ("VENUE" == Helper.getCurrentClientData().clientType.toUpperCase())) {
			isVenueClient = true;
		}
		if (!isVenueClient && ((Helper.getCurrentProjectData() != null) && (Helper.getCurrentProjectData().contractType != null) && (("VENUE" == Helper.getCurrentProjectData().contractType.toUpperCase()) || ("LIVE VENUE" == Helper.getCurrentProjectData().contractType.toUpperCase())))) {
			isVenueClient = true;
		}
		return isVenueClient;
	},

	isCommercialClient : function() {
		var isCommercialClient = true;
		var clientCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientType = "";
		if (clientCombo) {
			var clientRecord = Helper.getCurrentClientData();
			if (clientRecord) {
				clientType = clientRecord.clientType;
				if (clientRecord.clientId != null && clientType != null && clientType.length > 0) {
					if ("COMMERCIAL" == clientType.toUpperCase()) {
						isCommercialClient = true;
					} else {
						isCommercialClient = false;
					}
				}
				if ((isCommercialClient) && (Helper.getBatchType() != null) && (Helper.getBatchType().length > 0) && ("EXTRAS" == Helper.getBatchType().toUpperCase())) {
					isCommercialClient = false;
				}
			}
		}
		
		/*if ((Helper.getCurrentClientData().clientId != null)) {
			if ((Helper.getCurrentClientData() != null)
					&& (Helper.getCurrentClientData().clientType != null)
					&& (Helper.getCurrentClientData().clientType.length > 0)) {
						if ("COMMERCIAL"== Helper.getCurrentClientData().clientType.toUpperCase()) {
							isCommercialClient = true;
						} else {
							isCommercialClient = false;
						}
			}
			if ((isCommercialClient) 
					&& (Helper.getBatchType() != null)
					&& (Helper.getBatchType().length > 0) 
					&& ("EXTRAS" == Helper.getBatchType().toUpperCase())) {
				isCommercialClient = false;
			}
		}*/
		return isCommercialClient;
	},

	isCommercialProject : function() {
		var isCommercialProject = true;
		// var loginData = Helper.getLoginData();
		if ((Helper.getCurrentProjectData() != null)) {
			if ((Helper.getCurrentProjectData().contractType != null) && (Helper.getCurrentProjectData().contractType.length > 0)) {
				if ("COMMERCIAL" == Helper.getCurrentProjectData().contractType.toUpperCase()) {
					isCommercialProject = true;
				} else {
					isCommercialProject = false;
				}
			}
		}
		return isCommercialProject;
	},

	/*
	 * returns true if the user has been defined as a 'client' user - in other words, a user that is only authorized to view data from a single client, where the client-id is stored in the user's login record.
	 */
	isClientUser : function() {
		var isClientUser = true;
		var loginData = Helper.getLoginData();
		if (loginData != null) {
			isClientUser = (parseInt(loginData.clientId) > 0) ? true : false;
		}
		return (isClientUser);
	},

	/*
	 * returns true if the user has been defined as a 'project' user - in other words, a user that is only authorized to view data from a single project, where the project-id is stored in the user's login record. 'Project' users are usually created automatically when an external user creates a
	 * batch, but can be set up manually.
	 */
	isProjectUser : function() {
		var isProjectUser = true;
		var loginData = Helper.getLoginData();
		if (loginData != null) {
			isProjectUser = (Helper.isClientUser() && (parseInt(loginData.projectId) > 0)) ? true : false;
		}
		return (isProjectUser);
	},

	/*
	 * check if a user has a rol
	 */
	isUserHasRole : function(roleName) {
		var loginData = Helper.getLoginData().userRoles;
		for (var i = 0; i < loginData.length; i++ ) {
			if (roleName == loginData[i]) {
				return true;
			}
		}
		return false;
	},

	/**
	 * Checks if the client or card-type = venue.
	 * 
	 * @return true, if is venue
	 */
	isVenue : function(clientType, timecardType) {
		var isVenue = false;
		if ("VENUE" == clientType.toUpperCase()) {
			isVenue = true;
		}
		if (!isVenue && ("VENUE" == timecardType.toUpperCase())) {
			isVenue = true;
		}
		return isVenue;
	},

	/*
	 * returns true if the passed status is 'Open'
	 */
	isOpen : function(status) {
		var isOpen = false;
		if ((status != null) && (status.length > 0) && (status.toLowerCase().startsWith("open") || ((!Helper.isClientUser() && (status.toLowerCase()=="submitted" || "InReview".toUpperCase() == status.toUpperCase() || status.toLowerCase().startsWith("completed-ing")))))) {
			isOpen = true;
		}
		return isOpen;
	},

	showStatus : function(status) {
		var rs = status;
		if ((status != null) && (status != '')) {
			if ("Completed" == status) {
				rs = "Input Complete";
			}
			if ("Submitted" == status) {
				rs = "Submitted to CAPS";
			}
			if ("Approved" == status) {
				rs = "Review Complete";
			}
			if ("Sent" == status) {
				rs = "Imported";
			}
		}
		return rs;
	},
	/**
	 * returns true if the app is running on a client-only server, i.e. and external server
	 */
	isExternalUser : function() {
		/*
		 * boolean rc = true; ServerProperties.readProperties(); String clientOnly = ServerProperties.clientOnly; if ((clientOnly != null) && ("N".equalsIgnoreCase(clientOnly))) { rc = false; } return (rc);
		 */
		return false;
	},

	/**
	 * Checks if is internal user.
	 * 
	 * @return true, if is internal user
	 */
	isInternalUser : function() {
		return (Helper.getUserType() == "I" ? true : false);
	},

	// Common Function to Show Screen if not openend as tab item
	showScreen : function(nodeTxt, titleText, icon, xtypeofview, viewController, isHelpFile, searchText) {
		var nodeText = nodeTxt.replace(/ /g, '').replace('/', '');
		var hash = '!' + (nodeText || 'home');
		var itemSelector = '#' + nodeText;
		// Get Tabpanel Object
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		// Check timecards screen open or not if not open then open
		if (Ext.ComponentQuery.query(itemSelector, tabPanel)[0] != undefined) {
			// updating the url for routing
			viewController.redirectTo(hash);
		} else {
			// Open new if not Opened
			tabPanel.add({
				title : titleText,
				iconCls : icon,
				itemId : nodeText,
				xtype : xtypeofview,
				searchText : searchText,
				showHelpFile : isHelpFile,
				closable : true
			}).show();
			// updating the url for routing
			viewController.redirectTo(hash);
		}
	},

	// this would be used to get the dynamic store object and assign that dynamic store to some view like (popup gtn msges)
	getStoreObject : function(url, modelName, extraParamsObj, isAutoLoad) {
		if (extraParamsObj === undefined || extraParamsObj === null) {
			extraParamsObj = '';
		}
		if (isAutoLoad === undefined || isAutoLoad === null) {
			isAutoLoad = false;
		}
		return Ext.create('Ext.data.Store', {
			autoDestroy : true,
			model : modelName,
			autoLoad : isAutoLoad,
			proxy : {
				type : 'ajax',
				extraParams : extraParamsObj,
				url : url,
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		});
	},

	getReadOperationStore : function(webMethodName, paramsObject) {
		var readOperationStore = Ext.create('CapsPay.store.ServiceCommunication');
		readOperationStore.getProxy().api.read = webMethodName;
		readOperationStore.getProxy().setExtraParams(paramsObject);
		var crdOperation = new Ext.data.Operation({
			action : 'read'
		});
		return readOperationStore;
	},
	getUpdateOperationStore : function(webMethodName, paramsObject) {
		var updateOperationStore = Ext.create('CapsPay.store.ServiceCommunication');
		updateOperationStore.getProxy().api.update = webMethodName;
		updateOperationStore.getProxy().setExtraParams(paramsObject);
		var crdOperation = new Ext.data.Operation({
			action : 'update'
		});
		return updateOperationStore;
	},

	// common function to reload the grid after selection of combo value for example based upon contracts - load data in grid
	getStoreRecordsBasedUponId : function(store, cmb) {
		var val = cmb.getValue();
		var proxy = store.getProxy();

		// delete existing params and add new extra params to store
		delete (proxy.extraParams[cmb.valueField]);
		if (store.lastOptions && store.lastOptions.params) {
			delete (proxy.lastOptions.params[cmb.valueField]);
		}
		if (val != '' && val != undefined) {
			proxy.extraParams[cmb.valueField] = val;
		}

		// reload store
		store.load();
	},

	// function to remove the tabitem based upon header eor/client combo selection
	removeDependentTabItem : function(dependencyValue) {
		// get tabPanel object
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		var navController = Ext.ComponentQuery.query('navigationpanel')[0].getController();
		// get the navigation panel store(treepanel) and remove the dependent pages based upon Eor selection
		var menuListStore = navController.getStore('getMenuList');
		/* var menuListStore = Ext.ComponentQuery.query('#menuList')[0].getStore(); */
		var menuItemCount = menuListStore.getCount();
		for (var i = 0; i < menuItemCount; i++ ) {
			var record = menuListStore.getAt(i);
			if (record.get(dependencyValue)) {
				var itemSelector = record.get('xtype');
				// get the tabitem and remove it from tabpanel after eor change
				var currentTabItem = Ext.ComponentQuery.query(itemSelector, tabPanel)[0];
				if (currentTabItem != undefined) {
					if (currentTabItem.xtype == 'batch-timecard') {
						if (currentTabItem.getController().myMask != null) {
							currentTabItem.getController().myMask.hide();
							currentTabItem.getController().myMask = null;
						}
					}
					tabPanel.remove(currentTabItem);
				}
			}
		}

		// code to close the timecard window (hrc/crew/crew2/sag/extra)
		var hourTimecardWindow = Ext.ComponentQuery.query('batch-hourtimecard', tabPanel)[0];
		if (hourTimecardWindow != undefined) {
			tabPanel.remove(hourTimecardWindow);
		}

		// crew/crew2/venue
		var crewTimecardWindow = Ext.ComponentQuery.query('crewtimecard', tabPanel)[0];
		if (crewTimecardWindow != undefined) {
			tabPanel.remove(crewTimecardWindow);
		}

		// one day sag/extra
		var sagTimecardWindow = Ext.ComponentQuery.query('onedaysagtimecard', tabPanel)[0];
		if (sagTimecardWindow != undefined) {
			tabPanel.remove(sagTimecardWindow);
		}
		
		// code to close the offices window
		var officeWindow = Ext.ComponentQuery.query('setup-office', tabPanel)[0];
		if (officeWindow != undefined) {
			tabPanel.remove(officeWindow);
		}
	},

	/*
	 * Common code to display the msg like informational/error/warning/question like information -> Ext.MessageBox.INFO error -> Ext.MessageBox.ERROR warning -> Ext.MessageBox.WARNING
	 */
	showMessage : function(titleText, infoMsg, btn, showIcon) {
		Ext.MessageBox.show({
			title : titleText,
			msg : infoMsg,
			buttons : Ext.MessageBox.OK,
			animateTarget : btn != null ? btn.el : null,
			// fn: showResult,
			icon : showIcon
		});
	},
	// Confirmation popup - Pass Targeted function as parameter to the function
	showConfirmation : function(confirmMsg, title, targetFn) {
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : (confirmMsg != "") ? confirmMsg : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : targetFn

		});
	},
	// Progress popup - show progress window
	showProgressWin : function(msg, progressText) {
		// Progress msg
		Ext.MessageBox.show({
			msg : (msg != "") ? msg : 'Saving, please wait...',
			progressText : progressText,
			width : 300,
			wait : true,
			waitConfig : {
				interval : 200
			}
		});
	},

	sendAjaxRequest : function(viewController, serviceUrl, paramsObject, currentForm, currentGrid, isReloadGrid, message) {
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			params : paramsObject,
			// jsonData : formValues,
			success : function(response) {
				try {
					if (isReloadGrid)
						viewController.reloadGrid(currentGrid, currentForm);
					if (message != '' && message != null) {
						Helper.showMessage('Information', message, null, Ext.MessageBox.INFO);
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	checkUnionExistsOrNot : function(fieldName, fieldValue, fieldReference, unionLocalStore, me) {
		var recordIndex = unionLocalStore.findExact(fieldName, fieldValue);
		if (recordIndex == -1 && fieldValue >= 0) {
			me.lookupReference(fieldReference).setValue('');
		}
	},
	
	getFormattedNumericValue: function (val, format) {
		if (format === undefined) {
			format = '0.00';
		}
		
		return (Ext.isNumeric(val) && val != 0) ? Ext.util.Format.number(val, format) : "";
	},
	prefixTrackingKeySet : function(trackingKeyRecord) {
		var me = this;
		if (Helper.isCommercialClient()) {
			if (trackingKeyRecord.tk1Value.length == 1 && trackingKeyRecord.tk1Value.charAt(0) != '0') {
				trackingKeyRecord.tk1Value = '00' + trackingKeyRecord.tk1Value;
			} else if (trackingKeyRecord.tk1Value.length == 2 && trackingKeyRecord.tk1Value.charAt(0) != '0') {
				trackingKeyRecord.tk1Value = '0' + trackingKeyRecord.tk1Value;
			}
		}
		return trackingKeyRecord;
	},
	setTrackingKeys : function(currentController) {
		var me = currentController;
		var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
		if (trackingKeyRecord != undefined) {
			if (trackingKeyRecord.setName.toUpperCase() != 'NONE') {
				if (trackingKeyRecord.tk1Allow == 1) {
					if (trackingKeyRecord.tk1Req != null && trackingKeyRecord.tk1Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk1Name)) {
						me.lookupReference('tk1Name').setFieldLabel(trackingKeyRecord.tk1Name + "<span class='required-cls'>*</span>");
					} else {
						me.lookupReference('tk1Name').setFieldLabel(trackingKeyRecord.tk1Name);
					}
					me.lookupReference('tk1Column').setText(trackingKeyRecord.tk1Name);
					me.lookupReference('tk1Name').show();
					me.lookupReference('tk1Column').show();
				} else {
					me.lookupReference('tk1Name').hide();
					me.lookupReference('tk1Column').hide();
				}
				if (trackingKeyRecord.tk2Allow == 1) {
					if (trackingKeyRecord.tk2Req != null && trackingKeyRecord.tk2Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk2Name)) {
						me.lookupReference('tk2Name').setFieldLabel(trackingKeyRecord.tk2Name + "<span class='required-cls'>*</span>");
					} else {
						me.lookupReference('tk2Name').setFieldLabel(trackingKeyRecord.tk2Name);
					}
					me.lookupReference('tk2Column').setText(trackingKeyRecord.tk2Name);
					me.lookupReference('tk2Name').show();
					me.lookupReference('tk2Column').show();
				} else {
					me.lookupReference('tk2Name').hide();
					me.lookupReference('tk2Column').hide();
				}
				if (trackingKeyRecord.tk3Allow == 1) {
					if (trackingKeyRecord.tk3Req != null && trackingKeyRecord.tk3Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk3Name)) {
						me.lookupReference('tk3Name').setFieldLabel(trackingKeyRecord.tk3Name + "<span class='required-cls'>*</span>");
					} else {
						me.lookupReference('tk3Name').setFieldLabel(trackingKeyRecord.tk3Name);
					}
					me.lookupReference('tk3Column').setText(trackingKeyRecord.tk3Name);
					me.lookupReference('tk3Name').show();
					me.lookupReference('tk3Column').show();
				} else {
					me.lookupReference('tk3Name').hide();
					me.lookupReference('tk3Column').hide();
				}
				if (trackingKeyRecord.tk4Allow == 1) {
					if (trackingKeyRecord.tk4Req != null && trackingKeyRecord.tk4Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk4Name)) {
						me.lookupReference('tk4Name').setFieldLabel(trackingKeyRecord.tk4Name + "<span class='required-cls'>*</span>");
					} else {
						me.lookupReference('tk4Name').setFieldLabel(trackingKeyRecord.tk4Name);
					}
					me.lookupReference('tk4Column').setText(trackingKeyRecord.tk4Name);
					me.lookupReference('tk4Name').show();
					me.lookupReference('tk4Column').show();
				} else {
					me.lookupReference('tk4Name').hide();
					me.lookupReference('tk4Column').hide();
				}
				if (trackingKeyRecord.tk5Allow == 1) {
					if (trackingKeyRecord.tk5Req != null && trackingKeyRecord.tk5Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk5Name)) {
						me.lookupReference('tk5Name').setFieldLabel(trackingKeyRecord.tk5Name + "<span class='required-cls'>*</span>");
					} else {
						me.lookupReference('tk5Name').setFieldLabel(trackingKeyRecord.tk5Name);
					}
					me.lookupReference('tk5Column').setText(trackingKeyRecord.tk5Name);
					me.lookupReference('tk5Name').show();
					me.lookupReference('tk5Column').show();
				} else {
					me.lookupReference('tk5Name').hide();
					me.lookupReference('tk5Column').hide();
				}
				if (trackingKeyRecord.tk6Allow == 1) {
					if (trackingKeyRecord.tk6Req != null && trackingKeyRecord.tk6Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk6Name)) {
						me.lookupReference('tk6Name').setFieldLabel(trackingKeyRecord.tk6Name + "<span class='required-cls'>*</span>");
					} else {
						me.lookupReference('tk6Name').setFieldLabel(trackingKeyRecord.tk6Name);
					}
					me.lookupReference('tk6Column').setText(trackingKeyRecord.tk6Name);
					me.lookupReference('tk6Name').show();
					me.lookupReference('tk6Column').show();
				} else {
					me.lookupReference('tk6Name').hide();
					me.lookupReference('tk6Column').hide();
				}
				if (trackingKeyRecord.tk7Allow == 1) {
					if (trackingKeyRecord.tk7Req != null && trackingKeyRecord.tk7Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk7Name)) {
						me.lookupReference('tk7Name').setFieldLabel(trackingKeyRecord.tk7Name + "<span class='required-cls'>*</span>");
					} else {
						me.lookupReference('tk7Name').setFieldLabel(trackingKeyRecord.tk7Name);
					}
					me.lookupReference('tk7Column').setText(trackingKeyRecord.tk7Name);
					me.lookupReference('tk7Name').show();
					me.lookupReference('tk7Column').show();
				} else {
					me.lookupReference('tk7Name').hide();
					me.lookupReference('tk7Column').hide();
				}
				if (trackingKeyRecord.tk8Allow == 1) {
					if (trackingKeyRecord.tk8Req != null && trackingKeyRecord.tk8Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk8Name)) {
						me.lookupReference('tk8Name').setFieldLabel(trackingKeyRecord.tk8Name + "<span class='required-cls'>*</span>");
					} else {
						me.lookupReference('tk8Name').setFieldLabel(trackingKeyRecord.tk8Name);
					}
					me.lookupReference('tk8Column').setText(trackingKeyRecord.tk8Name);
					me.lookupReference('tk8Name').show();
					me.lookupReference('tk8Column').show();
				} else {
					me.lookupReference('tk8Name').hide();
					me.lookupReference('tk8Column').hide();
				}
				if (trackingKeyRecord.tk9Allow == 1) {
					if (trackingKeyRecord.tk9Req != null && trackingKeyRecord.tk9Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk9Name)) {
						me.lookupReference('tk9Name').setFieldLabel(trackingKeyRecord.tk9Name + "<span class='required-cls'>*</span>");
					} else {
						me.lookupReference('tk9Name').setFieldLabel(trackingKeyRecord.tk9Name);
					}
					me.lookupReference('tk9Column').setText(trackingKeyRecord.tk9Name);
					me.lookupReference('tk9Name').show();
					me.lookupReference('tk9Column').show();
				} else {
					me.lookupReference('tk9Name').hide();
					me.lookupReference('tk9Column').hide();
				}
				if (trackingKeyRecord.tk10Allow == 1) {
					if (trackingKeyRecord.tk10Req != null && trackingKeyRecord.tk10Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk10Name)) {
						me.lookupReference('tk10Name').setFieldLabel(trackingKeyRecord.tk10Name + "<span class='required-cls'>*</span>");
					} else {
						me.lookupReference('tk10Name').setFieldLabel(trackingKeyRecord.tk10Name);
					}
					me.lookupReference('tk10Column').setText(trackingKeyRecord.tk10Name);
					me.lookupReference('tk10Name').show();
					me.lookupReference('tk10Column').show();
				} else {
					me.lookupReference('tk10Name').hide();
					me.lookupReference('tk10Column').hide();
				}
			} else {
				if (me.lookupReference('trackingKeysFieldSet')) {
					me.lookupReference('trackingKeysFieldSet').hide();
				}
			}

		}
	},
	
	timecardInputConverter : function(value, record) {
		if (Ext.isNumeric(record.get('timecardDayId')) 
				&& (record.get('timecardDayId') <= 0 || (record.get('timecardDayId') > 0 && record.get('timeOut') == 0)) 
				&& Ext.isNumeric(value) && value == 0
		) {
			value = "";
		}
		// Return empty string if value is null, 0, or not numeric
		return (value == null || value == 0 || !Ext.isNumeric(value)) ? "" : Ext.util.Format.number(value, "0.00");
	} , 
	
	capsPayLogout : function(){
		Ext.Ajax.request({
			url : 'loginController/logout',
			timeout : 360000,
			method : 'GET',
			success : function(response) {							
				//("capspay  logout");
				//console.clear();
				//window.localStorage.clear();
				//	window.location.reload();

			},
			failure : function(response) {
				//("capspay  logout fail");
				//window.localStorage.clear();
				//window.location.reload();
			}
		});
	},
	
	
	
	
	
	otherServicesLogout : function() {
		Ext.Ajax.request({
			url : 'gtnController/logout',
			method : 'GET',
			success : function(conn, response, options, eOpts) {
				//('logout from gtn');
			}
		});
	
		Ext.Ajax.request({
			url : 'submitReportController/logout',
			method : 'GET',
			success : function(conn, response, options, eOpts) {
				//('logout from reports');
			}
		});
	},
	checkSession : function() {
		var status = false;
		Ext.Ajax.request({
			url : 'loginController/checkSession',
			method : 'GET',
			success : function(response) {
				var result = Ext.decode(response.responseText);
				//('success');
				if(result.securedToken != null){
					status =  true;
				}
				window.myvar = result.securedToken;
				
			},
			failure : function(response){
				//('fail check session from gtn');
				status = false;
			}
		});
		return status;
	} ,
	
	setUserData : function(result) {
		localStorage.setItem('userId', result.userId);
		localStorage.setItem('securityUserId', result.securityUserId);
		Helper.setLoginUserId(result.securityUserId);
		if (result.eorId != 0 || result.clientId != 0) {
			localStorage.setItem('eorId', result.eorId);
			localStorage.setItem('clientId', result.clientId);
			localStorage.setItem('clientName', result.clientName);
			localStorage.setItem('projectId', result.projectId);
			localStorage.setItem('batchId', 0);
			localStorage.setItem('batchType', '');
		} else {
			if (localStorage.getItem('eorId')) {
				localStorage.setItem('eorId', localStorage.getItem('eorId'));
			} else {
				localStorage.setItem('eorId', 0);
			}
			if (localStorage.getItem('clientId')) {
				localStorage.setItem('clientId', localStorage.getItem('clientId'));
			} else {
				localStorage.setItem('clientId', 0);
			}
			if (localStorage.getItem('clientName')) {
				localStorage.setItem('clientName', localStorage.getItem('clientName'));
			} else {
				localStorage.setItem('clientName', '');
			}
			if (localStorage.getItem('projectId')) {
				localStorage.setItem('projectId', localStorage.getItem('projectId'));
			} else {
				localStorage.setItem('projectId', 0);
			}
			if (localStorage.getItem('batchId')) {
				localStorage.setItem('batchId', localStorage.getItem('batchId'));
			} else {
				localStorage.setItem('batchId', 0);
			}
			if (localStorage.getItem('batchType')) {
				localStorage.setItem('batchType', localStorage.getItem('batchType'));
			} else {
				localStorage.setItem('batchType', '');
			}
		}
		// for permission
		if (result.userSecurables) {
			Permission.setUserSecurablesList(result.userSecurables);
		}
		if (result.userRoles) {
			Permission.setUserRolesList(result.userRoles);
			// Permission.setIsMasterAdmin(Permission.isUserAdmin(result.userRoles));
		}
		if (result.admin) {
			Permission.setIsMasterAdmin(result.admin);
		} else {
			Permission.setIsMasterAdmin(false);
		}
	},
	addUserInfo : function(userDto) {
		var status = false;
		Ext.Ajax.request({
			url : 'loginController/addUserInfo',
			method : 'POST',
			jsonData : userDto,
			headers : {
				"Content-Type" : "application/json"
			},
			success : function(response) {
				//("Successfuly updated user info");
			},
			failure : function(response){
				//('fail check session from gtn');
				status = false;
			}
		});
		return status;
	},
	encryptData : function(str) {
		var num = "BO3"
		str = str + '';
		var randomStr = 'DGHJWVBHSTYICGJDSEDDZ'
		var key = "2e35f242a46d67eeb74aabc37d5e5d05";
		for (var i = 0; i < str.length; i++) {
			var n = str[i];  
			num = num.concat(n).concat(randomStr[i]);
		}
		return num;
	},
	encryptStr : function(str) {
		str = str+'';
	    if (!str) str = "";
	    str = (str == "undefined" || str == "null") ? "" : str;
	    try {
	        var key = 146;
	        var pos = 0;
	        ostr = '';
	        while (pos < str.length) {
	            ostr = ostr + String.fromCharCode(str.charCodeAt(pos) ^ key);
	            pos += 1;
	        }

	        return ostr;
	    } catch (ex) {
	        return '';
	    }
},
 checkTimeBefore430 : function(date) {
		var yesterday = new Date();
		yesterday.setDate(yesterday.getDate()-1);
		yesterday.setHours(16);
		yesterday.setMinutes(30);
		
		var today = new Date();
		var achDebitDate = new Date(date);

		//Checking achDebit date is before 16:30  or not
		if(achDebitDate.getDate() == yesterday.getDate() 
				&& ((today.getHours() == 16  && today.getMinutes() <= 30) || today.getHours() < 16)) {
			if((achDebitDate.getHours() == 16  && achDebitDate.getMinutes() >= 30) 
					|| (achDebitDate.getHours() >= 17)) {
				return true;
			}
		} if((achDebitDate.getDate() == today.getDate()) 
				&& ((today.getHours() == 16  && today.getMinutes() <= 30) || today.getHours() < 16)){
			if((achDebitDate.getHours() == 16  && achDebitDate.getMinutes() <= 30) 
					|| (achDebitDate.getHours() < 16)) {
				return true;
			}
		} 
		return false;
	},
checkTimeBefore5pm : function(dt) {
	
	var now = new Date();
	var psthours = now.toLocaleString('en-US', {
			  timeZone: 'America/Los_Angeles',
			  hour: '2-digit',
			  minute: '2-digit',
			  second: '2-digit',
			});
    var selectedDate = new Date(dt);
	var abc =  psthours.substring(psthours.length-2,psthours.length);
    var pstHour = psthours.substring(0,5);
     if(selectedDate.getDate() == now.getDate() && pstHour >= "05:30" && pstHour< "12:00" && abc == 'PM'){  // today date && today time
           return true;
     }
        return false;
	},	
/*getInvoiceStatus : function(invoiceGroupId) {
		var status = '';
		var paramsObject = {
				invoiceGroupId : invoiceGroupId
		};
		Ext.Ajax.request({
			url : 'gtnController/getInvoiceDataById',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(response) {
				try {
					var json = Ext.util.JSON.decode(response.responseText)
					status =json.status;
					return status;
				} catch (ex) {
					//("Errro in helper : " + ex.Message);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
		return status;
	},*/	
	
	getInvoicesStatus : function(invoiceGroupIds) {
		var status = {};
		var paramsObject = {
				invoiceGroupIds : invoiceGroupIds
		};
		Ext.Ajax.request({
			url : 'invoiceController/getInvoiceDataById',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(response) {
				try {
					status = Ext.util.JSON.decode(response.responseText)
					return status;
				} catch (ex) {
					//("Errro in helper : " + ex.Message);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
		return status;
	},
	
	getBankId : function(officeId, eorId, invoiceGroupId) {
		var status = '';
		var paramsObject = {
				officeId : officeId,
				eorId : eorId,
				invoiceGroupId : invoiceGroupId
		};
		Ext.Ajax.request({
			url : 'preInvoiceAuditController/getOfficeId',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(response) {
				try {
					var json = Ext.util.JSON.decode(response.responseText)
					status =json;
					return status;
				} catch (ex) {
					//("Errro in helper : " + ex.Message);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
		return status;
	},

	
	getInvoiceGroupFinalizeStatus : function(invoiceGroupId){
		var isFinalized = 0;
		var paramsObject = {
				invoiceGroupId : invoiceGroupId
		};
		Ext.Ajax.request({
			url: 'preInvoiceAuditController/getInvoiceGroupFinalizeStatus',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(response) {
				try {
					isFinalized = Ext.util.JSON.decode(response.responseText);
					return isFinalized;
				} catch(ex) {
					//("Errro in helper : " + ex.Message);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				/*if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}*/
			}
		});
		return isFinalized;
	},
	
	getFileFormatsByCategory : function(category){
		var res;
		var paramsObject = {
				category : category
		};
		Ext.Ajax.request({
			url: 'commonController/getFileFormatTypeList',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(response) {
				try {
					res = Ext.util.JSON.decode(response.responseText);
					return res;
				} catch(ex) {
					//("Errro in helper : " + ex.Message);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
		return res;
	},
	
	openURLInNewWindow : function(serviceUrl) {
		var me = this;
		window.open(serviceUrl);
		return;
	},
	
	getCurrentBatchDetailByBatchId : function(batchId){
		var record = "";
		var paramsObject = {
				batchId : batchId
		};
		Ext.Ajax.request({
			url: 'batchController/getCurrentBatchDetailByBatchId',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(response) {
				try {
					record = Ext.util.JSON.decode(response.responseText);
					return record;
				} catch(ex) {
					//("Errro in helper : " + ex.Message);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
		return record;
	},
	getInvoiceGroupFinalizeStatusByBatchId : function(batchId){
		var isFinalized = 0;
		var paramsObject = {
			batchId : batchId
		};
		Ext.Ajax.request({
			url: 'preInvoiceAuditController/getInvoiceGroupFinalizeStatusByBatchId',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(response) {
				try {
					isFinalized = Ext.util.JSON.decode(response.responseText);
					return isFinalized;
				} catch(ex) {
					//("Errro in helper : " + ex.Message);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				/*if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}*/
			}
		});
		return isFinalized;
	},
	setLastLoginDateTime : function(userSecurityId) {
		var paramsObject = {
			userSecurityId : userSecurityId
		};
		Ext.Ajax.request({
			url : 'loginController/updateLastLoginTime',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(conn, response, options, eOpts) {
			},
			failure : function(conn, response, options, eOpts) {
			}
		});
	},
	getBatchStatusByBatchId : function(batchId){
		var batchStatus = "";
		var paramsObject = {
			batchId : batchId
		};
		Ext.Ajax.request({
			url: 'batchController/getBatchStatusByBatchId',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(response) {
				try {
					batchStatus = response.responseText;
					return batchStatus;
				} catch(ex) {
					//("Errro in helper : " + ex.Message);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
			}
		});
		return batchStatus;
	},
	 saveAPILog:function(methodName, step, msg, createdBy) {
		 const paramsObject = {
			 methodName: methodName,
			 step: step,
			 msg: msg,
			 createdBy: createdBy
		 };
		 Ext.Ajax.request({
			url: 'timecardController/saveAPILog',
			 method : 'GET',
			 async : false,
			 params : paramsObject,
			success: function (response) {
				//("Api  successfully completed");
			},
			failure: function (response) {
				//("Api failed");
			}
		});
	},
	getTimeCardHeaderStatus : function(timecardHeaderIds) {
		var status = {};
		var paramsObject = {
			timecardHeaderIds : timecardHeaderIds
		};
		Ext.Ajax.request({
			url : 'hourTimecardController/getTimeCardHeaderStatusData',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(response) {
				try {
					status = Ext.util.JSON.decode(response.responseText)
					return status;
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
		return status;
	},
	getInheritMpApprovedStatus : function(batchId){
		var record = "";
		var paramsObject = {
			batchId : batchId
		};
		Ext.Ajax.request({
			url: 'timecardController/getInheritMpApprovedStatus',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(response) {
				try {
					record = Ext.util.JSON.decode(response.responseText);
					return record;
				} catch(ex) {
					//("Error in helper : " + ex.Message);
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.message) {
					Ext.Msg.alert('Error', response.message);
				}
			}
		});
		return record;
	},
	forceLogout: function() {
		Ext.Ajax.request({
			url : 'loginController/logout',
			method : 'GET',
			success : function() {
				window.location.href = window.oktaLoginUrl + "?fromURI=" + window.currentHost;
			}
		});
	}
});