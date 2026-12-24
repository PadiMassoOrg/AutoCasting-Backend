package com.padimasso.autocasting.application.sitemetadata.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.SQLDelete;

@Entity
@Table(name = "event_type_option")
@Getter
@Setter
@SQLDelete(sql = "UPDATE event_type_option SET deleted = true WHERE id = ?")
public class EventTypeOptionEntity extends SiteMetadataBase {

    @Column(nullable = false, columnDefinition = "text")
    private String placeholderImageUrl;
}
