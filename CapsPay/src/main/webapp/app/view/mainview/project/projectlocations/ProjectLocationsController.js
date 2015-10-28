/**
* view controller of ProjectLocations view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.project.projectlocations.ProjectLocationsController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.project-projectlocations-viewctrl'
});
