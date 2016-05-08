/**
 * Client - Client Contract detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcontracts.ClientContracts',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientcontracts',
					title : 'Client Contracts',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientcontracts.ClientContractsModel',
							'CapsPay.view.adminview.client.clientcontracts.ClientContractsController',
							'CapsPay.view.adminview.client.clientcontracts.ClientContractsForm' ],
					controller : 'client-clientcontracts-viewctrl',
					viewModel : {
						type : 'client-clientcontracts-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'clientContractsGrid',
					formReference : 'clientContractsForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						enableGridFilter : true,
						// this model name property is used to add column level filter based
						// upon model data type
						modelName : 'CapsPay.model.client.ClientContract',
						reference : 'clientContractsGrid',
						columns : [ {
							xtype : 'rownumberer',
							resizable : true,
							minWidth : 45
						}, {
							text : 'Client Contract Id',
							minWidth : 120,
							hidden : true,
							dataIndex : 'clientContractId'
						}, {
							text : 'Contract Name',
							minWidth : 300,
							flex : 1,
							filterField:true,
							dataIndex : 'contractName'
						}, {
							text : 'Contract Type',
							minWidth : 200,
							flex : 1,
							filterField:true,
							dataIndex : 'contractType'
						}, {
							text : 'Client ID',
							minWidth : 100,
							hidden : true,
							dataIndex : 'clientId'
						}, {
							text : 'Contract ID',
							minWidth : 100,
							hidden : true,
							dataIndex : 'contractId'
						}, {
							text : 'Update Count',
							minWidth : 200,
							flex : 1,
							hidden : true,
							dataIndex : 'updateCount'
						} ],
						region : 'center',
						bind : {
							store : '{clientContractList}'
						},
						flex : 2,
						split : true
					}, {
						xtype : 'client-clientcontractsform',
						url : 'clientContractsController/saveOrUpdateClientContract',
						region : 'south',
						flex : 1,
						maxHeight : 150,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						isCopyContractBtn : true,
						permissionType : 'ClClientContract',
						reference : 'clientContractsForm'
					}

					],
					listeners:{
						afterrender : 'populateClientContractListBasedUponClient'
					}
				});