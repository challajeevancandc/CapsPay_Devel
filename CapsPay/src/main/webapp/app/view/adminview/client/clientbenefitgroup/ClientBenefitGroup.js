/**
 * Client - Client Benefit Group detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroup',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientbenefitgroup',
					title : 'Client Benefit Group',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupModel',
							'CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupController',
							'CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupForm' ],
					controller : 'client-clientbenefitgroup-viewctrl',
					viewModel : {
						type : 'client-clientbenefitgroup-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'clientBenefitGroupGrid',
					formReference : 'clientBenefitGroupForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						// this model name property is used to add column level filter based
						// upon model data type
						modelName : 'CapsPay.model.client.ClientBenefitGroup',
						reference : 'clientBenefitGroupGrid',
						columns : [ {
							xtype : 'rownumberer', minWidth : 30
						}, {
							text : 'Client Benefit Group Id',
							minWidth : 120,
							hidden : true,
							dataIndex : 'clientBenefitGroupId'
						}, {
							text : 'Benefit Group Id',
							minWidth : 120,
							hidden : true,
							dataIndex : 'benefitGroupId'
						}, {
							text : 'Benefit Group',
							minWidth : 200,
							flex : 1,
							dataIndex : 'benefitGroup'
						}, {
							text : 'Descritption',
							minWidth : 200,
							flex : 1,
							dataIndex : 'description'
						}, {
							text : 'Benefit Group Id',
							minWidth : 150,
							dataIndex : 'benefitGrpId'
						} ],
						region : 'center',
						bind : {
							store : '{clientBenefitGroupList}'
						},
						flex : 2,
						split : true
					}, {
						xtype : 'client-clientbenefitgroupform',
						url : 'clientBenefitGroupController/saveOrUpdateClientBenefitGroup',
						region : 'south',
						flex : 1,
						maxHeight : 150,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						permissionType : 'ClClientBenefitGrp',
						reference : 'clientBenefitGroupForm'
					}

					],
					listeners:{
						afterrender : 'populateClientBenefitGroupListBasedUponClient'
					}
				});