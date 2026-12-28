package com.jxust.grade.mapper;

import com.jxust.grade.entity.SysUser;
import org.apache.ibatis.annotations.*;

@Mapper
public interface UserMapper {

    @Select("SELECT * FROM sys_user WHERE username = #{username}")
    SysUser findByUsername(String username);

    @Select("SELECT * FROM sys_user WHERE id = #{id}")
    SysUser findById(Long id);

    @Select("SELECT COUNT(*) FROM sys_user WHERE username = #{username}")
    int countByUsername(String username);

    @Insert("INSERT INTO sys_user (username, password, real_name, role, ref_id, phone, email, status, created_at) " +
            "VALUES (#{username}, #{password}, #{realName}, #{role}, #{refId}, #{phone}, #{email}, #{status}, #{createdAt})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(SysUser user);

    @Update("UPDATE sys_user SET real_name = #{realName}, phone = #{phone}, email = #{email} WHERE id = #{id}")
    int updateProfile(SysUser user);

    @Update("UPDATE sys_user SET password = #{password} WHERE id = #{id}")
    int updatePassword(@Param("id") Long id, @Param("password") String password);

    @Delete("DELETE FROM sys_user WHERE username = #{username}")
    int deleteByUsername(String username);

    @Delete("DELETE FROM sys_user WHERE id = #{id}")
    int deleteById(Long id);
}