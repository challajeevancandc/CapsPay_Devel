/**
 * Main's client - AccruedFringes view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.accruedfringes.AccruedFringes', {
	extend : 'Ext.container.Container',
	xtype : 'client-accruedfringes',
	title : 'Project Accrued',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.client.accruedfringes.AccruedFringesModel',
			'CapsPay.view.mainview.client.accruedfringes.AccruedFringesController' ],
	controller : 'client-accruedfringes-viewctrl',
	viewModel : {
		type : 'client-accruedfringes-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'accruedFringesGrid',
	formReference : 'accruedFringesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		region : 'center',
		reference : 'accruedFringesGrid',
		enablePaging : {
			storeName : '{accruedFringesList}',
			buttons : [ {
				xtype : 'button',
				text : 'Report',
				iconCls : '',
				handler : 'onReportBtnClick'
			}, {
				xtype : 'tbseparator'
			} ]
		},
		tbar : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Fringe Type',
			labelWidth : 80,
			emptyText : 'Select Fringe Type...',
			reference : 'gridFringeTypeCmb',
			valueField : 'id',
			displayField : 'fringeTypes',
			queryMode : 'local',
			forceSelection : true,
			// listConfig : {
			// minWidth : 350
			// },
			// bind : {
			// store : '{fringeTypeList}'
			// },
			name : 'idfrFringeType'
		// listeners : {
		// select : 'onFringeTypeSelect'
		// }
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Show all Clients',
			inputValue : 1,
			uncheckedValue : 0
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Show Pending',
			inputValue : 1,
			uncheckedValue : 0
		}, '-' ],

		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'IdProject',
			dataIndex : 'idProject',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'idClient',
			dataIndex : 'idClient',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Client',
			dataIndex : 'clientName',
			flex:1,
			minWidth : 100
		},{
			text : 'Project',
			dataIndex : 'projName',
			flex:1,
			minWidth : 100
		},{
			text : 'Fringe Type',
			dataIndex : 'fringeType',
			flex:1,
			minWidth : 100
		}, {
			text : 'Batch',
			dataIndex : 'idBatch',
			flex:1,
			minWidth : 100
		},{
			text : 'Amount',
			dataIndex : 'fringeAmount',
			flex:1,
			minWidth : 100
		} ],
		bind : {
			store : '{accruedFringesList}'
		},
		flex : 1,
		split : true
	},
	// {
	// xtype : 'client-accruedfringesform',
	// url : '',
	// region : 'south',
	// flex : 1,
	// split : true,
	// collapsible : true,
	// hideCollapseTool : true,
	// header : false,
	// reference : 'accruedFringesForm'
	// }
	]
});