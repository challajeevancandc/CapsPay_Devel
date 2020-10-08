Ext.define('CapsPay.util.UserPreferencePageView', {
	alternateClassName : 'UserPreferencePageView',
	singleton : true,
	config : {
		isDefualt : 1
	},
	constructor : function(config) {
		this.initConfig(config);
	},

	getUserPreferenceGridColumns : function(currentGridView, pageViewId, updateCount, paramsObject, saveViewBtn, defaultViewBtn) {
		Ext.Ajax.request({
			url : 'userPreferencePageViewController/getUserPreferenceGridColumnsView',
			timeout : 360000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					if (!Ext.isEmpty(response.responseText)) {
						var record = Ext.decode(response.responseText);
						if (pageViewId != null) {
							pageViewId.setValue(record.userPreferencePageViewId);
						}
						if (updateCount != null) {
							updateCount.setValue(record.updateCount);
						}
						if (defaultViewBtn != null || defaultViewBtn != undefined) {
							defaultViewBtn.enable();
						}
						UserPreferencePageView.loadDefaultGridView(currentGridView.getColumns(), record.pageViewColumns, currentGridView);
					}
					if (saveViewBtn != null || saveViewBtn != undefined) {
						saveViewBtn.enable();
					}
				} catch (ex) {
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
	},
	
	loadDefaultGridView : function(defaultGridColumns, userColumnsViewData, currentView) {
		var usersDefaultColsSetting = Ext.decode(userColumnsViewData);		
		var store = currentView.getStore();
		var defaultSettingColumns = usersDefaultColsSetting.ColumnsOrder ? usersDefaultColsSetting.ColumnsOrder : [] ;
		
		var initialColumnsConfig = [];
		for (var j = 0; j < defaultGridColumns.length; j++) {
			var configCol = defaultGridColumns[j];
			if (configCol && typeof (configCol.getInitialConfig) === 'function') {
				var colCfg = configCol.initialConfig;
				initialColumnsConfig.push(colCfg);
			}
		}
		
		var userDefinedColumns = [];
		for (var i = 0; i < defaultSettingColumns.length; i++) {
			var settingCol = defaultSettingColumns[i];
			for (var j = 0; j < initialColumnsConfig.length; j++) {
				var definedCol = initialColumnsConfig[j];
				if (settingCol.dataIndex === definedCol.dataIndex) {
					definedCol.width = settingCol.width;
					definedCol.hidden = settingCol.hidden;
					userDefinedColumns.push(definedCol);
					initialColumnsConfig.splice(j,1);
					break;
				}
			}
		}
		
		//adding unsaved user preference columns
		if (initialColumnsConfig.length > 1) {
			for (var i = 1; i < initialColumnsConfig.length; i++) {
				var definedCol = initialColumnsConfig[i];
				userDefinedColumns.push(definedCol);
			}
		}
		
		//to reconfigure the grid columns
		currentView.reconfigure(store, userDefinedColumns);
	},
	
	saveUserPreferenceGridColumns : function(pageViewId, updateCount, paramsObject, defaultViewBtn) {
		Ext.Ajax.request({
			url : 'userPreferencePageViewController/saveUserPreferenceGridColumnsView',
			timeout : 360000,
			method : 'POST',
			jsonData : paramsObject,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						if (pageViewId != null) {
							pageViewId.setValue(record.userPreferencePageViewId);
						}
						if (updateCount != null) {
							updateCount.setValue(record.updateCount);
						}
						if (defaultViewBtn != null || defaultViewBtn != undefined) {
							defaultViewBtn.enable();
						}
					}
					Ext.MessageBox.hide();
				} catch (ex) {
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
	},
	
	deleteUserPreferenceGridColumns : function(paramsObject, defaultViewBtn) {
		Ext.Ajax.request({
			url : 'userPreferencePageViewController/deleteUserPreferenceGridColumnsView',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					if (defaultViewBtn != null || defaultViewBtn != undefined) {
						defaultViewBtn.disable();
					}
					Ext.MessageBox.hide();
				} catch (ex) {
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
	}
});