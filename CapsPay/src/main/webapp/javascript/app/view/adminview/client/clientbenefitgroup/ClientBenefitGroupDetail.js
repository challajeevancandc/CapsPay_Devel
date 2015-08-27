/**
 * Client - Client Benefit Group detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientbenefitgroupdetail',
					title : 'Client Benefit Group',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupDetailModel',
							'CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupDetailController',
							'CapsPay.view.adminview.client.clientbenefitgroup.ClientBenefitGroupForm' ],
					controller : 'client-clientbenefitgroupdetail-viewctrl',
					viewModel : {
						type : 'client-clientbenefitgroupdetail-viewmodel'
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
							xtype : 'rownumberer'
						}, {
							text : 'Id Client Benefit Group',
							minWidth : 120,
							hidden : true,
							dataIndex : 'id'
						}, {
							text : 'Id Benefit Group',
							minWidth : 120,
							hidden : true,
							dataIndex : 'idBenefitGroup'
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
							text : 'Benefit Grp Id',
							minWidth : 150,
							dataIndex : 'benefitGroupId'
						} ],
						region : 'center',
						bind : {
							store : '{clientBenefitGroupList}'
						},
						flex : 2,
						split : true
					}, {
						xtype : 'client-clientbenefitgroupform',
						url : '',
						region : 'south',
						flex : 1,
						maxHeight : 150,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						reference : 'clientBenefitGroupForm'
					}

					]
				});