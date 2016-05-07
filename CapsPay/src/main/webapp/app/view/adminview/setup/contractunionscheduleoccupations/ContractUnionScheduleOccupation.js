/**
 * Admin's setup - Contract Union Schedule Occupation detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupation',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-contractunionscheduleoccupation',
	title : 'Contract-Union-Schedule-Occs',
	requires : [
			'Ext.container.Container',
			'CapsPay.view.adminview.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationModel',
			'CapsPay.view.adminview.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationController',
			'CapsPay.view.adminview.setup.contractunionscheduleoccupations.ContractUnionScheduleOccupationForm' ],
	controller : 'setup-contractunionscheduleoccupation-viewctrl',
	viewModel : {
		type : 'setup-contractunionscheduleoccupation-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'contractUnionScheduleOccupationGrid',
	formReference : 'contractUnionScheduleOccupationForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [
			{
				xtype : 'customgrid',
				enableGridFilter : true,
				// this model name property is used to add column level filter based
				// upon model data type
				modelName : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
				reference : 'contractUnionScheduleOccupationGrid',
				tbar : [
						{
							xtype : 'combo',
							selectOnFocus : true,
							forceSelection : true,
							fieldLabel : 'Contract Name',
							cls : 'tbLblCls',
							labelSeparator : '',
							valueField : 'contractId',
							displayField : 'contractName',
							emptyText : 'Select Contract...',
							reference : 'gridContractNameCmb',
							name : 'contractId',
							queryMode : 'local',
							width : '40%',
							maxWidth : 300,
							listConfig : {
								minWidth : 300
							},
							bind : {
								store : '{contractList}'
							},
							listeners : {
								select : 'onContractSelect'
							}
						},
						{
							xtype : 'combo',
							selectOnFocus : true,
							forceSelection : true,
							fieldLabel : 'Union Local',
							cls : 'tbLblCls',
							labelSeparator : '',
							bind : {
								store : '{contractUnionComboListByContractId}'
							},
							valueField : 'contractUnionId',
							displayField : 'unionId',
							queryMode : 'local',
							name : 'contractUnionId',
							reference : 'gridContractUnoinLocalCmb',
							emptyText : 'Select Union...',
							maxWidth : 200,
							labelWidth : 80,
							width : '25%',
							listeners : {
								select : 'onContractUnionLocalSelect'
							}
						},
						{
							xtype : 'combo',
							selectOnFocus : true,
							forceSelection : true,
							fieldLabel : 'Schedule',
							cls : 'tbLblCls',
							labelSeparator : '',
							bind : {
								store : '{contractUnionScheduleComboListByUnionId}'
							},
							valueField : 'contractUnionScheduleId',
							displayField : 'scheduleCode',
							queryMode : 'local',
							name : 'contractUnionScheduleId',
							emptyText : 'Select Schedule...',
							maxWidth : 200,
							labelWidth : 70,
							width : '25%',
							reference : 'contractUnionScheduleCombo',
							listeners : {
								select : 'onContractUnionLocalScheduleSelect'
							}
						}, {
							xtype : 'checkbox',
							fieldLabel : 'Is Active',
							cls : 'tbLblCls',
							reference : 'isActiveCheckBox',
							labelSeparator : '',
							maxWidth : 80,
							labelWidth : 60,
							inputValue : 1,
							uncheckedValue : 0,
							checked : true,
							name : 'isActive',
							listeners : {
								change : 'loadContractUnionScheduleOccupationList'
							}
						}],

				columns : [ {
					xtype : 'rownumberer',
					width : 40
				}, {
					text : 'ScheduleOccupationId',
					dataIndex : 'contractUnionScheduleOccupationId',
					hidden : true,
					// flex : 1,
					minWidth : 150
				}, {
					text : 'ScheduleId',
					dataIndex : 'contractUnionScheduleId',
					hidden : true,
					// flex : 1,
					minWidth : 100
				}, {
					text : 'Update Count',
					dataIndex : 'updateCount',
					minWidth : 100,
					// flex : 1,
					hidden : true
				}, {
					text : 'Occ Code',
					dataIndex : 'occupationCode',
					// flex : 1,
					minWidth : 120,
					filterField : true 
				}, {
					text : 'Description',
					dataIndex : 'description',
					flex : 1,
					minWidth : 350,
					filterField : true 
				},

				{
					text : 'Gty Days',
					dataIndex : 'guaranteeDays',
					// flex:1,
					minWidth : 100,
					filterField : true 
				}, {
					text : 'Gty Hours',
					dataIndex : 'guaranteeHours',
					renderer:  Ext.util.Format.numberRenderer('0.00'),
					// flex:1,
					minWidth : 100,
					filterField : true 
				}, {
					text : 'Dist Gty Hours',
					dataIndex : 'distantGuaranteeHours',
					renderer:  Ext.util.Format.numberRenderer('0.00'),
					// flex:1,
					hidden : true,
					minWidth : 120
				}, {
					text : 'Dist Gty Days',
					dataIndex : 'distantGuaranteeDays',
					// flex:1,
					hidden : true,
					minWidth : 120
				}, {
					text : 'Am Occ Code',
					dataIndex : 'amOccCode',
					minWidth : 120,
					// flex : 1,
					hidden : true
				}, {
					text : 'Calc Prod Fee',
					dataIndex : 'isCalcProdFee',
					minWidth : 120,
					// flex : 1,
					hidden : true
				}, {
					text : 'WComp Code',
					dataIndex : 'workersCompensationTypeCode',
					minWidth : 100,
					filterField : true 
				}, {
					text : 'WComp Override',
					dataIndex : 'workersCompensationFeeOverride',
					minWidth : 120,
					hidden : true
				}, {
					text : 'Union Occupation Code',
					dataIndex : 'unionOccupationCode',
					minWidth : 150,
					filterField : true 
				}, {
					text : 'Active',
					dataIndex : 'isActive',
					minWidth : 100,
					filterField:{
						xtype:'combobox',
						store : [
							['=0', '0'],
							['=1', '1']
						]
					}
				},

				{
					text : 'Talent',
					dataIndex : 'isTalent',
					hidden : true,
					minWidth : 100
				},
				{
					text : 'NY MTF',
					dataIndex : 'isNyMtf',
					hidden : true,
					minWidth : 100
				},
				{
					text : 'Allowed For Corp',
					dataIndex : 'isAllowedForCorp',
					hidden : true,
					minWidth : 100
				},
				{
					text : 'UpdateUser',
					dataIndex : 'updateUser',
					hidden : true,
					minWidth : 100
				} ],
				region : 'center',
				bind : {
					store : '{setupContractUnionScheduleOccupationList}'
				},
				flex : 1,
				split : true
			},
			{
				xtype : 'setup-contractunionscheduleoccupationform',
				url : 'contractUnionScheduleOccupationController/saveOrUpdateContractUnionScheduleOccupation',
				region : 'south',
				flex : 2,
				maxHeight : 330,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				permissionType : 'HgScheduleOccupation',
				reference : 'contractUnionScheduleOccupationForm'
			}

	]
});