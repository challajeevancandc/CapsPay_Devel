package com.capspay.dto.projects;

public class ProjectLocationEventDto {

    private Integer projectLocationId;

    public ProjectLocationEventDto(Integer projectLocationId) {
        this.projectLocationId = projectLocationId;
    }

    public Integer getProjectLocationId() {
        return projectLocationId;
    }

    public void setProjectLocationId(Integer projectLocationId) {
        this.projectLocationId = projectLocationId;
    }
}
