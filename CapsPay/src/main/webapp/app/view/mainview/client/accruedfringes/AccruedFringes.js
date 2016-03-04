/**
 * Main's client - AccruedFringes view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.accruedfringes.AccruedFringes',
{
	extend : 'Ext.container.Container',
	xtype : 'client-accruedfringes',
	title : 'Project Accrued',
	requires : [
			'Ext.container.Container',
			'CapsPay.view.mainview.client.accruedfringes.AccruedFringesModel',
			'CapsPay.view.mainview.client.accruedfringes.AccruedFringesController' ],
	controller : 'client-accruedfringes-viewctrl',
	viewModel : {
		type : 'client-accruedfringes-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'accruedFringesGrid',
	formReference : 'accruedFringesForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'north',
		xtype : 'container',
		margin : '5 5 5 5',
		layout : {
			type : 'hbox'
		},
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Fringe Type',
			cls : 'tbLblCls',
			labelWidth : 80,
			emptyText : 'Select Fringe Type...',
			reference : 'fringeTypeCmb',
			valueField : 'fringeTypeId',
			displayField : 'fringeTypes',
			queryMode : 'local',
			width : '30%',
			maxWidth : 250,
			labelSeparator : '',
			listConfig : {
				minWidth : 350
			},
			bind : {
				store : '{fringeTypeList}'
			},
			name : 'fringeTypeId',
			listeners : {
				select : 'onFringeTypeSelect'
			}
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Show all Clients',
			cls : 'tbLblCls',
			width : '20%',
			maxWidth : 130,
			labelSeparator : '',
			margin : '0 0 0 10',
			inputValue : 1,
			uncheckedValue : 0,
			reference : 'cbIsShowAllClients',
			listeners : {
				change : 'onShowAllClientsChecked'
			}
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Show Pending',
			cls : 'tbLblCls',
			width : '20%',
			maxWidth : 130,
			labelSeparator : '',
			margin : '0 0 0 10',
			inputValue : 1,
			uncheckedValue : 0,
			reference : 'cbIsShowPending',
			listeners : {
				change : 'onShowPendingChecked'
			}
		} ]
	}, {
		xtype : 'customgrid',
		titleText : 'Projects with Unpaid Accrued Fringes',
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
			} ,{
				xtype : 'button',
				text : 'Refresh List',
				iconCls : '',
				handler : 'onRefreshBtnClick'
			},
			{
				xtype : 'button',
				text : 'Clear Filter',
				cls : 'tbLblCls',
				margin : '0 0 0 10',
				iconCls : 'clearFilter-icon',
				iconAlign : 'left',
				scale : 'small',
				disabled : true,
				listeners : {
					click : 'onClearFilterBtnClick'
				}
			
		}
			]
		},
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Project Id',
			dataIndex : 'projectId',
			minWidth : 100,
			hidden : true
		}, {
			text : 'ClientId',
			dataIndex : 'clientId',
			minWidth : 100,
			hidden : true
		}, /*{
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		},*/ {
			text : 'Client',
			dataIndex : 'clientName',
			flex : 1,
			minWidth : 100
		}, {
			text : 'Project',
			dataIndex : 'projectName',
			flex : 1,
			minWidth : 100
		}, {
			text : 'Fringe Type',
			dataIndex : 'fringeType',
			flex : 1,
			minWidth : 100
		}, {
			text : 'Batch',
			dataIndex : 'batchId',
			flex : 1,
			minWidth : 100
		}, {
			text : 'Amount',
			dataIndex : 'fringeAmount',
			renderer:  Ext.util.Format.numberRenderer('0.00'),
			flex : 1,
			minWidth : 100
		} ],
		bind : {
			store : '{accruedFringesList}'
		},
		split : true
	} ],
	listeners : {
		afterrender : 'populateFringesBasedOnClientId'
	}
});