/**
 * Admin's setup - w/c group details view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetails', {
	extend : 'Ext.container.Container',
	xtype : 'setup-wcgroupdetails',
	title : 'W/C Group Details',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters', 'Ext.ux.CheckColumn',
			'CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailsController',
			'CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailsModel',
			'CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailsForm' ],
	controller : 'setup-wcgroupdetails-viewctrl',
	viewModel : {
		type : 'setup-wcgroupdetails-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'wcGroupDetailsGrid',
	formReference : 'wcGroupDetailsForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.setup.WcGroupDetail',
		reference : 'wcGroupDetailsGrid',
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'W/C Group',
			cls : 'tbLblCls',
			labelSeparator : '',
			valueField : 'wcGroupId',
			displayField : 'wcGroup',
			name:'wcGroupId',
			forceSelection : true,
			emptyText : 'Select Group...',
			reference : 'wcGroupCmb',
			queryMode : 'local',
			width : '50%',
			maxWidth : 350,
			labelWidth : 100,
			listConfig : {
				minWidth : 400
			},
			bind : {
				store : '{wcGroupList}'
			},
			listeners : {
				select : 'onWcGroupStateSelect'
			}

		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'State',
			cls : 'tbLblCls',
			labelSeparator : '',
			valueField : 'state',
			displayField : 'name',
			name:'state',
			emptyText : 'Select State...',
			reference : 'wcGroupStateCmb',
			forceSelection : true,
			queryMode : 'local',
			width : '50%',
			maxWidth : 150,
			labelWidth : 50,
			listConfig : {
				minWidth : 150
			},
			bind : {
				store : '{stateList}'
			},
			listeners : {
				select : 'onWcGroupStateSelect'
			}
		}],
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Wc State Id',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'wcGroupDetailId'
		}, {
			text : 'Wc Code Id',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'wcCodeId'
		}, {
			text : 'Wc Group Id',
			minWidth : 100,
			hidden : true,
			flex : 1,
			dataIndex : 'wcGroupId'
		}, {
			text : 'State',
			minWidth : 100,
			flex : 1,
			dataIndex : 'state'
		}, {
			text : 'W/C Code',
			minWidth : 200,
			flex : 1,
			dataIndex : 'wcCode'
		},{
			text : 'Sub W/C Code',
			minWidth : 200,
			flex : 1,
			dataIndex : 'subWorkersCompCode'
		}, {
			//xtype: 'checkcolumn',
			text : 'Based On Hours',
			minWidth : 150,
			flex : 1,
			dataIndex : 'isBasedOnHours',
			align : 'center',
			renderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
			 	 var checked = parseInt(value);
			 	 return '<img src="resources/images/' + (checked ? "checked.gif" : "unchecked.gif") + '">';
			}
		}, {
			text : 'Exclude Corps',
			minWidth : 120,
			flex : 1,
			dataIndex : 'isExcludeCorporations',
			align : 'center',
			renderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
			 	 var checked = parseInt(value);
			 	 return '<img src="resources/images/' + (checked ? "checked.gif" : "unchecked.gif") + '">';
			}
		}, {
			text : "Employee Worker's Comp",
			minWidth : 120,
			flex : 1,
			dataIndex : 'isEmployeeWorkersComp',
			align : 'center',
			renderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
			 	 var checked = parseInt(value);
			 	 return '<img src="resources/images/' + (checked ? "checked.gif" : "unchecked.gif") + '">';
			}
		}, {
			text : 'Rate',
			minWidth : 200,
			flex : 1,
			renderer:  Ext.util.Format.numberRenderer('0.000000'),
			dataIndex : 'rate'
		}, {
			text : 'Limit',
			minWidth : 200,
			flex : 1,
			renderer:  Ext.util.Format.numberRenderer('0.0000'),
			dataIndex : 'limit'
		}, {
			text : 'Effective Date',
			minWidth : 200,
			flex : 1,
			dataIndex : 'effectiveDate'
		}, {
			text : 'Update User',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateUser'
		}, {
			text : 'UpdateDatetime',
			minWidth : 150,
			hidden : true,
			flex : 1,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update Count',
			minWidth : 130,
			hidden : true,
			flex : 1,
			dataIndex : 'updateCount'
		} ],
		bind : {
			store : '{setupWcGroupDetailsList}'
		},
		flex : 1//,
//		listeners : {
//			itemclick : 'onWcGroupDetailsSelect'
//		}
	}, {
		xtype : 'setup-wcgroupdetailsform',
		region : 'south',
		url : 'wcGroupDetailsController/saveOrUpateWcGroupDetail',
		flex : 2,
		maxHeight : 210,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		isExportBtn : true,
		isImportBtn : true,
		permissionType : 'CfWcState',
		reference : 'wcGroupDetailsForm'
	}

	]
});