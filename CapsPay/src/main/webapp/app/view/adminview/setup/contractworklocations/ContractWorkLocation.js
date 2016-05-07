/**
 * Setup-contract work location detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocation',
{
	extend : 'Ext.container.Container',
	xtype : 'setup-contractworklocations',
	title : 'Contract Work Locations',
	requires : [
			'Ext.container.Container',
			'Ext.grid.filters.Filters',
			'CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocationController',
			'CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocationModel',
			'CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocationForm' ],
	controller : 'setup-contractworklocations-viewctrl',
	viewModel : {
		type : 'setup-contractworklocations-viewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridReference : 'contractWorkLocationGrid',
	formReference : 'contractWorkLocationForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [
			{
				region : 'center',
				xtype : 'customgrid',
				enableGridFilter : true,
				// this model name property is used to add column level filter based
				// upon model data type
				modelName : 'CapsPay.model.setup.ContractWorkLocation',
				reference : 'contractWorkLocationGrid',
				tbar : [ {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Contract Name',
					cls : 'tbLblCls',
					labelSeparator : '',
					valueField : 'contractId',
					displayField : 'contractName',
					forceSelection : true,
					emptyText : 'Select Contract...',
					queryMode : 'local',
					reference : 'gridContractWorkLocationCmb',
					width : '50%',
					maxWidth:400,
					listConfig : {
						minWidth : 300
					},
					bind : {
						store : '{contractList}'
					},
					listeners : {
						select : 'onContractNameSelect'
					}

				}
				],

				columns : [ {
					xtype : 'rownumberer',
					width : 40
				}, {
					text : 'ContractWorkLocation Id',
					width : 100,
					hidden : true,
					dataIndex : 'contractWorkLocationId'
				},{
					text : 'Location Id',
					width : 100,
					hidden : true,
					dataIndex : 'locationId'
				}, {
					text : 'Loc Code',
					width : 100,
					flex : 1,
					dataIndex : 'locationCode',
					filterField : true 
				}, {
					text : 'Loc Name',
					flex : 1,
					dataIndex : 'locationName',
					filterField : true 
				},{
					text : 'Contract Id',
					width : 100,
					dataIndex : 'contractId',
					hidden : true
				}, {
					text : 'Update Count',
					width : 130,
					hidden : true,
					dataIndex : 'updateCount'
				} ],
				bind : {
					store : '{setupContractWorkLocationList}'
				},
				flex : 1
			},
			{
				xtype : 'setup-contractworklocationform',
				region : 'south',
				url : 'contractWorkLocationController/saveOrUpdateContractWorkLocation',
				flex : 1,
				maxHeight : 140,
				split : true,
				collapsible : true,
				hideCollapseTool : true,
				header : false,
				isCopyBtn : false,
				permissionType : 'HgContractWorkLocation',
				reference : 'contractWorkLocationForm'
			}

	]
});