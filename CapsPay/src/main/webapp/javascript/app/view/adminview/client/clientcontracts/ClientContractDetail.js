/**
 * Client - Client Contract detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcontracts.ClientContractDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientcontractdetail',
					title : 'Client Contracts',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.client.clientcontracts.ClientContractDetailModel',
							'CapsPay.view.adminview.client.clientcontracts.ClientContractDetailController',
							'CapsPay.view.adminview.client.clientcontracts.ClientContractForm' ],
					controller : 'client-clientcontractdetail-viewctrl',
					viewModel : {
						type : 'client-clientcontractdetail-viewmodel'
					},
					// added property to get the grid object and form
					// dynamically
					gridReference : 'clientContractGrid',
					formReference : 'clientContractForm',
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
						modelName : 'CapsPay.model.client.ClientContract',
						reference : 'clientContractGrid',
						columns : [ {
							xtype : 'rownumberer'
						}, {
							text : 'Id Client Contract',
							minWidth : 120,
							hidden : true,
							dataIndex : 'id'
						}, {
							text : 'Contract Name',
							minWidth : 300,
							flex : 1,
							dataIndex : 'coontractName'
						}, {
							text : 'Contract Type',
							minWidth : 200,
							flex : 1,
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
						xtype : 'client-clientcontractform',
						url : '',
						region : 'south',
						flex : 1,
						maxHeight : 150,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						isCopyContractBtn : true,
						reference : 'clientContractForm'
					}

					]
				});