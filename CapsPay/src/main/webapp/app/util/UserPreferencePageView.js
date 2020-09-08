Ext.define('CapsPay.util.UserPreferencePageView', {
	alternateClassName : 'UserPreferencePageView',
	singleton : true,
	config : {
		isDefualt : 1
	},
	constructor : function(config) {
		this.initConfig(config);
	},

	getUserPreferenceGridColumns : function(currentPage, pageViewId, updateCount, paramsObject, saveViewBtn, defaultViewBtn) {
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
						UserPreferencePageView.loadDefaultGridView(currentPage, record.pageViewColumns);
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
	
	loadDefaultGridView : function(defaultColumnsView, userColumnsViewData) {
		var pageViewColumns = Ext.decode(Ext.util.Format.htmlDecode(userColumnsViewData));
	    var columnsSaved = pageViewColumns.ColumnOrder;
		var grid = defaultColumnsView;
		var columnsOnView = grid.columns;
		if (columnsSaved.length > 0) {
			for (var x = 0; x < columnsOnView.length; x++) {
				var columnOnView = columnsOnView[x];
				for (var y = 0; y < columnsSaved.length; y++) {
					var columnSaved = columnsSaved[y];
					if (columnOnView.dataIndex == columnSaved.Name) {
						grid.headerCt.move(columnOnView.fullColumnIndex, columnSaved.DisplayOrder - 1);
						columnOnView.setWidth(columnSaved.Width);
						columnOnView.setVisible(!(columnSaved.Hidden));
					}
				}
			}
		}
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