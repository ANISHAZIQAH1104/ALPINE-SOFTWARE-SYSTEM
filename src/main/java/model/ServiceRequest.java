package model;

public class ServiceRequest {
    private String requestID;
    private String requestTitle;
    private String requestRemark;
    private String assignedTo;
    private String assignStatus;
    private String assignedDate;
    private int assignLevel;
    private String requestEvidence;
    private String completionEvidence;
    private String completeDate;
    private String requestType;
    private String companyPackageID;
    private String userID;
    private String categoryID;

    // Medan tambahan hasil JOIN untuk paparan JSP
    private String compName;
    private String categoryName;
    private String assignedByName;

    public ServiceRequest() {}

    public String getRequestID() { return requestID; }
    public void setRequestID(String requestID) { this.requestID = requestID; }

    public String getRequestTitle() { return requestTitle; }
    public void setRequestTitle(String requestTitle) { this.requestTitle = requestTitle; }

    public String getRequestRemark() { return requestRemark; }
    public void setRequestRemark(String requestRemark) { this.requestRemark = requestRemark; }

    public String getAssignedTo() { return assignedTo; }
    public void setAssignedTo(String assignedTo) { this.assignedTo = assignedTo; }

    public String getAssignStatus() { return assignStatus; }
    public void setAssignStatus(String assignStatus) { this.assignStatus = assignStatus; }

    public String getAssignedDate() { return assignedDate; }
    public void setAssignedDate(String assignedDate) { this.assignedDate = assignedDate; }

    public int getAssignLevel() { return assignLevel; }
    public void setAssignLevel(int assignLevel) { this.assignLevel = assignLevel; }

    public String getRequestEvidence() { return requestEvidence; }
    public void setRequestEvidence(String requestEvidence) { this.requestEvidence = requestEvidence; }

    public String getCompletionEvidence() { return completionEvidence; }
    public void setCompletionEvidence(String completionEvidence) { this.completionEvidence = completionEvidence; }

    public String getCompleteDate() { return completeDate; }
    public void setCompleteDate(String completeDate) { this.completeDate = completeDate; }

    public String getRequestType() { return requestType; }
    public void setRequestType(String requestType) { this.requestType = requestType; }

    public String getCompanyPackageID() { return companyPackageID; }
    public void setCompanyPackageID(String companyPackageID) { this.companyPackageID = companyPackageID; }

    public String getUserID() { return userID; }
    public void setUserID(String userID) { this.userID = userID; }

    public String getCategoryID() { return categoryID; }
    public void setCategoryID(String categoryID) { this.categoryID = categoryID; }

    public String getCompName() { return compName; }
    public void setCompName(String compName) { this.compName = compName; }

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }

    public String getAssignedByName() { return assignedByName; }
    public void setAssignedByName(String assignedByName) { this.assignedByName = assignedByName; }
}