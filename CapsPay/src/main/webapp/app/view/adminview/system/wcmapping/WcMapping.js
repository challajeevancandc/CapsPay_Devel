/**
 * system's W/c Mapping details
 * 
 * @author svangara
 */

Ext
		.define(
				'CapsPay.view.adminview.system.wcmapping.WcMapping',
				{
					extend : 'Ext.container.Container',
					xtype : 'system-wcmapping',
					title : 'Workers Comp Mapping',

					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.system.wcmapping.WcMappingModel',
							'CapsPay.view.adminview.system.wcmapping.WcMappingController',
							'CapsPay.view.adminview.system.wcmapping.WcMappingForm' ],
					controller : 'system-wcmapping-viewctrl',
					viewModel : {
						type : 'system-wcmapping-viewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridReference : 'wcMappingGrid',
					formReference : 'wcMappingForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						// this model name property is used to add column level
						// filter based upon model data type
						modelName : 'CapsPay.model.system.WcMapping',
						reference : 'wcMappingGrid',
						dockedItems : [ {
							xtype : 'toolbar',
							dock : 'top',
							layout : 'hbox',
							defaults : {
								labelSeparator : ''
							},
							items : [ {
								xtype : 'combo',
								selectOnFocus : true,
								bind : {
									store : '{contractTypeComboList}'
								},
								valueField : 'value',
								displayField : 'value',
								listConfig : {
									minWidth : 200
								},
								queryMode : 'local',
								fieldLabel : 'Contract Type',
								cls : 'tbLblCls',
								forceSelection : true,
								reference : 'contractTypeCombo',
								allowBlank : false,
								name : 'contractType',
								listeners : {
									select : 'onContractTypeSelect'
								}

							}, {
								xtype : 'combo',
								selectOnFocus : true,
								padding : '5 5 0 0',
								fieldLabel : 'Work Comp',
								cls : 'tbLblCls',
								reference : 'workersCompensationCombo',
								bind : {
									store : '{systemWcTypeList}'
								},
								queryMode : 'local',
								name : 'workersCompensationId',
								valueField : 'workersCompensationId',
								displayField : 'workersCompensationType',
								allowBlank : false,
								anchor : '25%',
								listeners : {
									select : 'onWorkCompTypeSelect'
								}
							} ]
						} ],
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'WcMapping Id',
							dataIndex : 'workersCompenastionMappingId',
							minWidth : 200,
							flex : 1,
							hidden : true
						}, {
							text : 'Contract Type',
							dataIndex : 'contractType',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'WcType Id',
							dataIndex : 'workersCompensationId',
							minWidth : 150,
							flex : 1,
							hidden : true
						}, {
							text : 'Update Count',
							dataIndex : 'updateCount',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'State',
							dataIndex : 'state',
							minWidth : 300,
							flex : 1
						}, {
							text : 'Am Wcomp Code',
							dataIndex : 'workersCompensationCode',
							minWidth : 500,
							flex : 1
						} ],
						region : 'center',
						bind : {
							store : '{systemWcMappingList}'
						},
						flex : 2,
						split : true
					}, {
						xtype : 'system-wcmappingform',
						url : 'wcMappingController/saveOrUpdateWcMapping',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						permissionType : 'AxWorkCompMapping',
						reference : 'wcMappingForm'
					}

					]
				});