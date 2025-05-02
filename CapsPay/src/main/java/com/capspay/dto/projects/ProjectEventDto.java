package com.capspay.dto.projects;

public class ProjectEventDto {

    private Integer projectId;

    public ProjectEventDto(Integer projectId) {
        this.projectId = projectId;
    }

    public Integer getProjectId() {
        return projectId;
    }

    public void setProjectId(Integer projectId) {
        this.projectId = projectId;
    }
}
