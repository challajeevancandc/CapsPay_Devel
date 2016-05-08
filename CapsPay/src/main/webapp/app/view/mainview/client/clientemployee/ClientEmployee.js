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
						enableGridFilter : true,
						region : 'center',
						modelName : 'CapsPay.model.client.ClientEmployee',
						reference : 'clientEmployeeGrid',
						enablePaging : {
							storeName : '{clientEmployeeList}'
						},

						columns : [ {
							xtype : 'rownumberer',
							minWidth : 50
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
							minWidth : 250,
							filterField : true
						}, {
							text : 'First Name',
							dataIndex : 'firstName',
							minWidth : 250,
							filterField : true
						}, {
							text : 'SSN',
							dataIndex : 'ssn',
							minWidth : 150,
							filterField : true
						}, {
							text : 'Email',
							dataIndex : 'email',
							minWidth : 200,
							filterField : true
						}, {
							text : 'Corp Ind',
							dataIndex : 'isCorpInd',
							minWidth : 100,
							hidden : true
						}, {
							text : 'Suta State',
							dataIndex : 'sutaState',
							flex : 1,
							minWidth : 150,
							filterField : true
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
						url : '',
						//url : 'clientEmployeeController/saveOrUpdateClientEmployee',
						region : 'south',
						flex : 1,
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						isEOREmpBtn : true,
						isSaveBtn : false,
						isDeleteBtn : false,
						reference : 'clientEmployeeForm'
					} ],
					listeners : {
						afterrender : 'populateClientEmployeeListBasedUponClient'
					}
					
				});