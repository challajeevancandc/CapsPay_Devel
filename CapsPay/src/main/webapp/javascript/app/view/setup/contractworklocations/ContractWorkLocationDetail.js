/**
 * Setup-contract work location detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractworklocations.ContractWorkLocationDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-contractworklocationsdetail',
					title : 'Contract Work Locations',
					requires : [
							'Ext.container.Container',
							'Ext.grid.filters.Filters',
							'CapsPay.view.setup.contractworklocations.ContractWorkLocationDetailController',
							'CapsPay.view.setup.contractworklocations.ContractWorkLocationDetailModel',
							'CapsPay.view.setup.contractworklocations.ContractWorkLocationForm',
							'CapsPay.view.common.CustomComboGrid' ],
					controller : 'setup-contractworklocationsdetail-viewctrl',
					viewModel : {
						type : 'setup-contractworklocationsdetail-viewmodel'
					},
					//added property to get the grid object and form xtype dynamically
					gridReference : 'contractWorkLocationGrid',
					formReference : 'contractWorkLocationoForm',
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
								reference : 'contractWorkLocationGrid',
								tbar : [ {
									xtype : 'combo',
									fieldLabel : 'Contract Name',
									valueField : 'id',
									displayField : 'contractName',
									emptyText : 'Select Contract...',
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
										select : 'onContractSelect'
									}

								},
								{
									xtype:'tbseparator'
								}
								],

								columns : [ {
									xtype : 'rownumberer',
									width : 40
								}, {
									text : 'Loc Code',
									width : 100,
									dataIndex : 'locCode'
								}, {
									text : 'Loc Name',
									flex : 1,
									dataIndex : 'locName'
								},

								{
									text : 'IdUnionJurisdiction',
									width : 100,
									dataIndex : 'id',
									hidden : true
								}, {
									text : 'IdContractLocation',
									width : 100,
									dataIndex : 'idContract',
									hidden : true
								}, {
									text : 'Update Count',
									width : 130,
									hidden : true,
									dataIndex : 'updateCount'
								} ],
								bind : {
									store : '{setupContractWorkLocationsList}'
								},
								flex : 1
							},
							{
								xtype : 'setup-contractworklocationform',
								region : 'south',
								url : 'contractWorkLocationController/saveOrUpdateContractWorkLocation',
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								isCopyBtn : false,
								reference : 'contractWorkLocationoForm'
							}

					]
				});