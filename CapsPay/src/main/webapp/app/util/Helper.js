/**
 * This singleton class is used to provide some variable value throughout
 * application like global variable
 * 
 * @author kshahu
 */

Ext.define('CapsPay.util.Helper', {
	alternateClassName : 'Helper',
	singleton : true,
	requires : ['Ext.grid.filters.Filters','Ext.form.FieldContainer','Ext.form.field.Text'],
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
		appLogo : 'resources/images/logo.png',
		loginUserId : 8264,
		//variable is used as global
		eorId : 0,
		clientId : 0,
		projectId : 0,
		batchId : 0,
		batchType : null,
		trackingKeySetId : 0,
		contractType : '',
		isVenueClient : false,
		isAdminApp : true,
		//for external client settings
		isClientUser : false,
		isProjectUser : false,
		isMasterAdmin : false
	},
	constructor : function(config) {
		this.initConfig(config);
						
	},
	// function to check whether user has permission or not
	isUserAuthorized : function(menuName, delimiter) {
		/*if (loginData.isMasterAdmin()) {
			//Admin role is authorized for everything
			return true;
		} else {
			//check through the list of secureables for this user
			Set<String> secured = loginData.getAuths();
			for(String securable : secured){
				int domain = (delimiter==null||delimiter.isEmpty())?-1:securable.lastIndexOf(delimiter);
				if(domain==-1){
					if(menuName.equals(securable)) return true;
				}else{
					if(menuName.equals(securable.substring(0,domain))) return true;
				}
			}
		}
		return false;*/

		return true;
	},
	
	//Common Function to Show Screen if not openend as tab item
	showScreen : function(nodeText, titleText, icon, xtypeofview,
			viewController) {
		var nodeText = nodeText.replace(/ /g, '').replace('/', '');
		var hash = '!' + (nodeText || 'home');
		var itemSelector = '#' + nodeText;
		//Get Tabpanel Object
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		//Check timecards screen open or not if not open then open
		if (Ext.ComponentQuery.query(itemSelector, tabPanel)[0] != undefined) {
			// updating the url for routing
			viewController.redirectTo(hash);
		} else {
			//Open new if not Opened
			tabPanel.add({
				title : titleText,
				iconCls : icon,
				itemId : nodeText,
				xtype : xtypeofview,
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
	
	getReadOperationStore: function(webMethodName, paramsObject) {
        var readOperationStore = Ext.create('CapsPay.store.ServiceCommunication');
        readOperationStore.getProxy().api.read =  webMethodName;
        readOperationStore.getProxy().setExtraParams(paramsObject);
        var crdOperation = new Ext.data.Operation({ action : 'read' });
        return readOperationStore
    },
    getUpdateOperationStore: function(webMethodName, paramsObject) {
        var updateOperationStore = Ext.create('CapsPay.store.ServiceCommunication');
        updateOperationStore.getProxy().api.update = webMethodName;
        updateOperationStore.getProxy().setExtraParams(paramsObject);
        var crdOperation = new Ext.data.Operation({ action : 'update' });
        return updateOperationStore
    },

	//common function to reload the grid after selection of combo value for example based upon contracts - load data in grid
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
	removeDependentTabItem : function (dependencyValue) {
		// get tabPanel object
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		// get the navigation panel store(treepanel) and remove the dependent pages based upon Eor selection
		var menuListStore = Ext.ComponentQuery.query('#menuList')[0].getStore();
		var menuItemCount = menuListStore.getCount();
		for(var i = 0 ; i < menuItemCount ; i++){
			var record =  menuListStore.getAt(i);
			if(record.get(dependencyValue)){
				var itemSelector = record.get('xtype');
				// get the tabitem and remove it from tabpanel after eor change
				var currentTabItem = Ext.ComponentQuery.query(itemSelector,tabPanel)[0];
				if (currentTabItem != undefined) {
					tabPanel.remove(currentTabItem);
				}
			}
		}
	},
	
	/* Common code to display the msg like informational/error/warning/question
	 *  like information ->  Ext.MessageBox.INFO
	 *  error -> Ext.MessageBox.ERROR
	 *  warning -> Ext.MessageBox.WARNING
	 * */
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
	//Confirmation popup - Pass Targeted function as parameter to the function
	showConfirmation : function(confirmMsg, title, targetFn) {
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm?',
			msg : (confirmMsg != "") ? confirmMsg : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : targetFn

		});
	},
	//Progress popup - show progress window
	showProgressWin : function(msg, progressText) {
		//Progress msg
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
	
	sendAjaxRequest : function(viewController, serviceUrl, paramsObject, currentForm , currentGrid , isReloadGrid , message){
		Ext.Ajax.setTimeout(120000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout: 120000, //120 seconds
			method : 'POST',
			params : paramsObject,
			//jsonData : formValues,
			success : function(response) {
				try {
					if(isReloadGrid)
						viewController.reloadGrid(currentGrid,	currentForm);
					if(message != '' && message != null){
						Helper.showMessage('Information', message, null, Ext.MessageBox.INFO);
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