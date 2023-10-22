/**
 * this is the detail view of state minimum call
 * 
 * @author varun.malempati
 */

Ext.define('CapsPay.view.adminview.setup.statemincall.StateMinCall', {
	extend : 'Ext.form.Panel',
	xtype : 'setup-statemincall',
	title : 'State Minimum Call',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.setup.statemincall.StateMinCallModel', 'CapsPay.view.adminview.setup.statemincall.StateMinCallController', 'CapsPay.view.adminview.setup.statemincall.StateMinCallForm'],
	controller : 'setup-statemincall-viewctrl',
	viewModel : {
		type : 'setup-statemincall-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'stateMinCallGrid',
	formReference : 'stateMinCallForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		enableGridFilter : true,
		// this model name property is used to add column level filter based upon model data type
		modelName : 'CapsPay.model.setup.StateMinCall',
		region : 'center',
		reference : 'stateMinCallGrid',
		// titleText : 'State Minimum Call',
		
		tbar : [{
			xtype : 'combo',
			selectOnFocus : true,
			cls : 'tbLblCls',
			fieldLabel : 'Union Local',
			labelSeparator : '',
			maxWidth : 250,
			bind : {
				store : '{unionLocalList}'
			},
			valueField : 'unionLocalId',
			displayField : 'unionId',
			emptyText : 'Select Union...',
			queryMode : 'local',
			// forceSelection : true,
			name : 'unionLocalId',
			reference : 'statemincallunionLocalIdcmb',
			listeners : {
				select : 'onUnionLocalSelect'
			},
			width : '25%'
		}],
		
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'State Min Call Id',
			dataIndex : 'stateMinCallId',
			minWidth : 150,
			flex : 1,
			hidden : true
		}, {
			text : 'Union Local Id',
			dataIndex : 'unionLocalId',
			minWidth : 150,
			hidden : true,
			flex : 1
		}, {
			text : 'Union Id',
			dataIndex : 'unionId',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'State Code',
			dataIndex : 'stateCode',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Loc Code',
			dataIndex : 'locationCode',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Location Id',
			dataIndex : 'locationId',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Min Call Hours',
			renderer : Ext.util.Format.numberRenderer('0.00'),
			dataIndex : 'minCall',
			minWidth : 100,
			flex : 1,
			filterField : true
		}, {
			text : 'Effective Date',
			dataIndex : 'effectiveDate',
			minWidth : 120,
			flex : 1,
			filterField : true
		}, {
			text : 'Active',
			dataIndex : 'isActive',
			minWidth : 80,
			flex : 1,
			filterField : true
		}],
		bind : {
			store : '{setupStateMinCall}'
		},
		flex : 1.5,
		split : true
	}, {
		xtype : 'setup-statemincallform',
		url : 'stateMinCallController/saveOrUpdateStateMinCall',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'HgStateMinCall',
		reference : 'stateMinCallForm'
	}

	]
});