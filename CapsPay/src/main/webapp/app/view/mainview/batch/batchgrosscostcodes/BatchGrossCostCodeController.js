/**
 * Batch - Batch Gross Cost Code detail ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchgrosscostcodes.BatchGrossCostCodeController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.batch-batchgrosscostcode-viewctrl'
				});
