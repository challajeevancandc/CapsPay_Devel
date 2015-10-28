/**
 * Project - ProjectBatchFees detail ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbatchfees.ProjectBatchFeesController', {
			extend : 'Ext.app.ViewController',
			/*
			 * this mixin provides the save/delete/update/clear/refresh
			 * functionality on respective button click
			 */
			mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
			alias : 'controller.project-projectbatchfees-viewctrl'
		});
