package com.jxust.grade.mapper;

import com.jxust.grade.entity.Major;
import org.apache.ibatis.annotations.*;

import java.util.List;

@Mapper
public interface MajorMapper {

    @Select("SELECT * FROM major ORDER BY id")
    List<Major> findAll();

    @Select("SELECT * FROM major WHERE id = #{id}")
    Major findById(Long id);

    @Insert("INSERT INTO major (major_code, major_name, department, duration) VALUES (#{majorCode}, #{majorName}, #{department}, #{duration})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(Major major);

    @Update("UPDATE major SET major_code = #{majorCode}, major_name = #{majorName}, department = #{department}, duration = #{duration} WHERE id = #{id}")
    int update(Major major);

    @Delete("DELETE FROM major WHERE id = #{id}")
    int deleteById(Long id);

    @Select("SELECT COUNT(*) FROM major WHERE major_code = #{code} AND id <> #{excludeId}")
    int countByCode(@Param("code") String code, @Param("excludeId") Long excludeId);

    @Select("SELECT COUNT(*) FROM major WHERE major_name = #{name} AND id <> #{excludeId}")
    int countByName(@Param("name") String name, @Param("excludeId") Long excludeId);
}