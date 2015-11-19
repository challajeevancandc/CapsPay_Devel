/**
 * Cost Code Search window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupations.OccupationCodeSearchWindow',
{
	extend : 'Ext.window.Window',
	requires : [
	 			//'CapsPay.model.setup.CostGroupDetail', 'CapsPay.model.setup.CostGroupOverHead', 'CapsPay.model.setup.CostCode',
	 			///CapsPay/src/main/webapp/javascript/app/view/adminview/setup/costgroupdetails/CostGroupDetailsController
	 			// 'Ext.grid.filters.Filters',
	 			'CapsPay.view.adminview.setup.contractunionscheduleoccupations.OccupationCodeSearchWindowController',
	 			'CapsPay.view.adminview.setup.contractunionscheduleoccupations.OccupationCodeSearchWindowModel' ],
	controller : 'setup-contractunionscheduleoccupations-occupationcodesearch-viewctrl',
	viewModel : {
		type : 'setup-contractunionscheduleoccupations-occupationcodesearch-viewmodel'
	},
	//parentViewController : null,
	xtype : 'occupationCodeSearchWindow',
	gridReference : 'occupationCodeSearchGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 550,
	height : 500,
	title : 'Occupation Code Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		margin : 10,
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			bind : { 
				store : '{occupationComboList}' 
			},			
			value : 'occ_code',
			forceSelection : true,
			width : '30%',
			maxWidth : 150,
			reference : 'occupationCodeSearchableFieldCmb'
		}, {
			xtype : 'textfield',
			margin : '0 0 0 10',
			width : '30%',
			maxWidth : 150,
			reference : 'txtOccupationCode',
			listeners : {
				specialkey : 'onEnterClick'
			}
		}, {
			xtype : 'button',
			margin : '0 0 0 10',
			text : 'Submit',
			handler : 'onOccupationCodeSearchBtnClick'
		} ]
	}, {
		xtype : 'grid',
		flex : 1,
		reference : 'occupationCodeSearchGrid',
		modelName : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
		autoScroll : true,
		// title : 'Cost Code Search',
		columns : [ {
			text : 'Contract',
			dataIndex : 'contractName',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Description',
			dataIndex : 'description',
			flex : 1,
			minWidth : 200
		}, {
			text : 'Union #',
			dataIndex : 'unionId',
			minWidth : 100
		}, {
			text : 'Occ Code',
			dataIndex : 'occupationCode',
			minWidth : 100
		} ],
		bind : {
			store : '{occupationCodeSearchList}'
		},
		listeners : {
			itemdblclick : 'onGridRecordSelect'
		}
	}

	]
});