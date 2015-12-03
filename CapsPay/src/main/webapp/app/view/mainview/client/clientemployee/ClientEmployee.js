/**
 * Main's client - ClientEmployee view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientemployee.ClientEmployee',
				{
					extend : 'Ext.container.Container',
					xtype : 'client-clientemployee',
					title : 'Project Accrued',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.client.clientemployee.ClientEmployeeModel',
							'CapsPay.view.mainview.client.clientemployee.ClientEmployeeController',
							'CapsPay.view.mainview.client.clientemployee.ClientEmployeeForm' ],
					controller : 'client-clientemployee-viewctrl',
					viewModel : {
						type : 'client-clientemployee-viewmodel'
					},
					// added property to get the grid object and form dynamically
					gridReference : 'clientEmployeeGrid',
					formReference : 'clientEmployeeForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'customgrid',
						region : 'center',
						modelName : 'CapsPay.model.client.ClientEmployee',
						reference : 'clientEmployeeGrid',
						enablePaging : {
							storeName : '{clientEmployeeList}'
						},

						columns : [ {
							xtype : 'rownumberer',
							minWidth : 40
						}, {
							text : 'clientId',
							dataIndex : 'clientId',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Update Count',
							dataIndex : 'updateCount',
							minWidth : 100,
							flex : 1,
							hidden : true
						}, {
							text : 'ClientEmployee Id',
							dataIndex : 'clientEmployeeId',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Last Name',
							dataIndex : 'lastName',
							minWidth : 250
						}, {
							text : 'First Name',
							dataIndex : 'firstName',
							minWidth : 250
						}, {
							text : 'SSN',
							dataIndex : 'ssn',
							minWidth : 150
						}, {
							text : 'Email',
							dataIndex : 'email',
							minWidth : 200
						}, {
							text : 'Corp Ind',
							dataIndex : 'isCorpInd',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Suta State',
							dataIndex : 'sutaState',
							flex : 1,
							minWidth : 150
						}, {
							text : 'W-comp Type',
							dataIndex : 'workersCompTypeCode',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Am Employee Num',
							dataIndex : 'amEmployeeNumber',
							minWidth : 100,
							hidden : true
						} ],
						bind : {
							store : '{clientEmployeeList}'
						},
						flex : 1,
						split : true
					}, {
						xtype : 'client-clientemployeeform',
						url : 'clientEmployeeController/saveOrUpdateClientEmployee',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						isEOREmpBtn : true,
						reference : 'clientEmployeeForm'
					} ],
					listeners : {
						afterrender : 'populateClientEmployeeListBasedUponClient'
					}
					
				});