/**
 * Admin's setup - Contract Union Schedule Occupation Scale detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScale',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-contractunionscheduleoccupationscale',
	title : 'Contract-Union-Schedule-Occ-Scale',
	requires : [
			'Ext.container.Container', 'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleModel',
			'CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleController',
			'CapsPay.view.adminview.setup.contractunionscheduleoccupationscale.ContractUnionScheduleOccupationScaleForm' ],
	controller : 'setup-contractunionscheduleoccupationscale-viewctrl',
	viewModel : {
		type : 'setup-contractunionscheduleoccupationscale-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'contractUnionScheduleOccupationScaleGrid',
	formReference : 'contractUnionScheduleOccupationScaleForm',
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
				modelName : 'CapsPay.model.setup.ContractUnionScheduleOccupationScale',
				reference : 'contractUnionScheduleOccupationScaleGrid',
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
							width : '20%',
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
							reference : 'gridContractUnoinScheduleCmb',
							emptyText : 'Select Schedule...',
							maxWidth : 200,
							labelWidth : 70,
							width : '20%',
							listeners : {
								select : 'onContractUnionLocalScheduleSelect'
							}
						}, {
							xtype : 'combo',
							selectOnFocus : true,
							forceSelection : true,
							fieldLabel : 'Occ Code',
							cls : 'tbLblCls',
							labelSeparator : '',
							bind : {
								store : '{contractUnionScheduleOccupationComboListByScheduleId}'
							},
							valueField : 'contractUnionScheduleOccupationId',
							displayField : 'occupationCode',
							tpl: Ext.create('Ext.XTemplate',
					                  '<tpl for=".">',
					                   '<div class="x-boundlist-item">',
					                     '{occupationCode} - {description}',
					                   '</div>',
					                  '</tpl>'
							),
							listConfig : {
								minWidth : 300
							},
							queryMode : 'local',
							emptyText : 'Select Occ Code...',
							reference : 'gridContractUnoinScheduleOccCmb',
							name : 'contractUnionScheduleOccupationId',
							maxWidth : 200,
							labelWidth : 70,
							width : '20%',
							listeners : {
								select : 'onContractUnionLocalScheduleOccCodeSelect'
							}
						} ],

				columns : [ {
					xtype : 'rownumberer',
					width : 40
				}, {
					text : 'Scale Rate Id',
					dataIndex : 'contractUnionScheduleOccupationScaleId',
					hidden : true,
					// flex : 1,
					minWidth : 150
				}, {
					text : 'Schedule Occupation Id',
					dataIndex : 'contractUnionScheduleOccupationId',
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
					text : 'Prod',
					dataIndex : 'prod',
					// flex : 1,
					minWidth : 120,
					filterField : true 
				}, {
					text : 'Effective Date',
					dataIndex : 'effectiveDate',
					//renderer:Ext.util.format.dateRenderer(Helper.getDefaultDateFormat()),
					flex : 1,
					minWidth : 200,
					filterField : true 
				},
				{
					text : 'Scale Rate',
					dataIndex : 'scaleRate',
					// flex:1,
					minWidth : 100,
					filterField : true ,
					renderer:  Ext.util.Format.numberRenderer('0.000000')
				}, {
					text : 'Rate Units',
					dataIndex : 'rateUnits',
					// flex:1,
					minWidth : 100,
					filterField : true 
				}, {
					text : 'Distant Scale Rate',
					dataIndex : 'distantScaleRate',
					// flex:1,
					minWidth : 150,
					filterField : true,
					renderer:  Ext.util.Format.numberRenderer('0.000000')
				}, {
					text : 'Hourly Scale Rate',
					dataIndex : 'hourlyScaleRate',
					// flex:1,
					hidden : true,
					minWidth : 120,
					renderer:  Ext.util.Format.numberRenderer('0.000000')
				}, {
					text : 'Hourly OT Scale Rate',
					dataIndex : 'hourlyScaleOtRate',
					minWidth : 150,
					renderer:  Ext.util.Format.numberRenderer('0.000000'),
					// flex : 1,
					hidden : true
				}, {
					text : 'Contract Type',
					dataIndex : 'contractType',
					minWidth : 120,
					// flex : 1,
					hidden : true
				}, {
					text : 'Prod Fee',
					renderer:  Ext.util.Format.numberRenderer('0.000000'),
					dataIndex : 'scaleProdFee',
					minWidth : 100,
					filterField : true 
				}, {
					text : 'Prod Fee Units',
					dataIndex : 'scaleProdFeeUnits',
					minWidth : 120,
					hidden : true
				}, {
					text : 'Distant Hourly Scale Rate',
					dataIndex : 'distantHourlyScaleRate',
					renderer:  Ext.util.Format.numberRenderer('0.000000'),
					hidden : true,
					minWidth : 150
				}, {
					text : 'Distant Hourly OT Rate',
					dataIndex : 'distantHourlyScaleOtRate',
					renderer:  Ext.util.Format.numberRenderer('0.000000'),
					hidden : true,
					minWidth : 150
				},
				{
					text : 'Distant Prod Fee',
					dataIndex : 'distantScaleProdFee',
					renderer:  Ext.util.Format.numberRenderer('0.000000'),
					hidden : true,
					minWidth : 100
				},
				{
					text : 'Benefit Hourly Scale Rate',
					dataIndex : 'benefitHourlyScaleRate',
					renderer:  Ext.util.Format.numberRenderer('0.000000'),
					hidden : true,
					minWidth : 200
				},
				{
					text : 'UpdateUser',
					dataIndex : 'updateUser',
					hidden : true,
					minWidth : 100
				} ],
				region : 'center',
				bind : {
					store : '{setupContractUnionScheduleOccupationScaleList}'
				},
				flex : 1,
				split : true
			},
			{
				xtype : 'setup-contractunionscheduleoccupationscaleform',
				url : 'contractUnionScheduleOccupationScaleController/saveOrUpdateContractUnionScheduleOccupationScale',
				region : 'south',
				flex : 2,
				maxHeight : 330,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				permissionType : 'HgScaleRate',
				reference : 'contractUnionScheduleOccupationScaleForm'
			}

	]
});