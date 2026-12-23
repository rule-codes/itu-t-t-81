enum Reference: String, CaseIterable {
    case grey
    case point
    case full
    case wide
    case quarter
    case restarting
    case progressive
    case progressiveGrey
    case progressiveFull
    case dot
    case optimized
}

extension Reference {
    var file: [UInt8] {
        switch self {
        case .grey:
            decoded(
                """
                /9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoK\
                CgoKBggLDAsKDAkKCgr/wAALCAANABEBAREA/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUF\
                BAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW\
                V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi\
                4+Tl5ufo6erx8vP09fb3+Pn6/9oACAEBAAA/AP0A/Zf/AOCkekat+z/5Wn6bPd3Ist0ZbftWR0ZjkMrbxuTGFLAbyuMDJ/G3/grR\
                /wAFIYNc+KMVjo12NOjed3tY1tF3RSDhXMZJHCEIrhl3Z3MTghvjb/h5D4m/6Aekf+CG1/8AjNf0mfso/safDbxJ8CLg3ojC6RaO\
                ixizGHiVUcJkMGADEFQSVUryrdvx9/4Ks/sX/DvUfHcuqjUJ0k3BIn2YdGFoZFclGXceqNuByioMgqS3zB/wyd8Lv+gXb/8AgGlf\
                /9k=
                """
            )

        case .point:
            decoded(
                """
                /9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoK\
                CgoKBggLDAsKDAkKCgr/wAALCAABAAEBAREA/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUF\
                BAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW\
                V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi\
                4+Tl5ufo6erx8vP09fb3+Pn6/9oACAEBAAA/APvyv//Z
                """
            )

        case .full:
            decoded(
                """
                /9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoK\
                CgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoK\
                CgoKCgoKCgr/wAARCAANABEDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUF\
                BAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW\
                V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi\
                4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC\
                AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVm\
                Z2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq\
                8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD76/ZJ/wCCklhd/Ar7RrMUWp5gEMH2q7jDMhUhRtEZjYKEcbFYliclFZmFf6geM/iLwNHg\
                VuM43UeaKSUuaMbppRbvFe6+W7jeLsmm5I/afp0eGfBTw9SftbSlHlvOy95N3jKU1aaknKVkuRNRupcycvx6/wCCun/BSnT9Z+M0\
                w0+31S45EtiiyoYoHkYMAVZs7dpdPn4ZSy8bRX+B2E8ReBqfiZP6u6cGpRgo80tVzP3ZOTi4ydnypWabtJQbi4/zf9Dnwz8PMx4t\
                o4mpGm1NaKLhNz5Xa01PlnJpNtvmbXLFSanFOXyr/wAPAPGP/Q3n/wADJf8A41X9rf8AESeHP+fdX/wop/8AyJ/sV/xCvw2/58Q/\
                8n/+RP6Kv2A/2O/h/Z/AS00y61a+uYriNlhaRzviJiinLk5wzF3XORggNkHe1fU/SG4YeH4LhRniZyk4SXNtq2qPNo+a948zfNeU\
                XySbs5P/AAL+nP4j8V14qSrvl/dTtK0n++53a7W6a1lbmmm02tz8ff8AgrX+w34C8R/GfVrUeILq3eG5jmtZQrP5fn4bo8h6BWBx\
                tDFs4G0Cv8IMHlVSt4uyy1VpJxryUprTmtO2kYuPKrtu3NJ6tNyu7/zX9FDjjP8AAcUTlSrSVrSSUrJSm5JyilZJ+63Zpq/JblUE\
                n8i/8Mg+C/72n/8Agrf/AOPV/bn9gUv+grEf+Dn/AJH+u3/Ea86/6B4fdH/5A//Z
                """
            )

        case .wide:
            decoded(
                """
                /9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoK\
                CgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoK\
                CgoKCgoKCgr/wAARCAAJABMDASEAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUF\
                BAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW\
                V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi\
                4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC\
                AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVm\
                Z2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq\
                8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD71/Y+/wCCj+nf8M9R6i+lmGx0rSAyFH3R/wCryACcOp4JbLZ3DJUMdjfkJ/wV8/4KP5+L\
                dxJHpbXQnhMX2ie4E4mh3Ljy8spLFHIIYLhclTktn9G+nz4g8HU+MsnVOcG3yN8qhK0bJqLs1qn15mkot6RcT1PEfw68PKn0yMJU\
                iqdvaW1teSupNe69FLe8Uovmk5Kzbl5b4E/4KQed4Q09pb/xLERbhVTTbP8Ac7QSFK75sjIAJHTJOCRiiv6lyTxK8JqeTYaLwNJt\
                U4K/t6av7q1t7TT06H+2OF4KyanhoQjSVkklrLa3lK33adj9Bv2Ef+SJeHf+vEfykr8f/wDgpp/yVXUf+vZP/R5r/GP6cX/JYZH/\
                ANfIf+kI/wCfDxZ/5T9wv/YQ/wD0uRc/Zg/5IZof/bz/AOlUtFfvWA/3Gl/hj+SP91cF/udP/DH8kf/Z
                """
            )

        case .quarter:
            decoded(
                """
                /9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAx\
                NDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIy\
                MjIyMjIyMjL/wAARCAAVACMDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUF\
                BAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW\
                V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi\
                4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC\
                AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVm\
                Z2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq\
                8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDvdD8XgaISMPhCy+449/c/lXkHj7xju1HyyFIQgDPUYH545x/+o59m8O+FLc6MF3qhIxwM\
                45Pc49f/AK1eQ/ELweq3rvxksPunJ/Tr1/X6VPG+Y476zR/dHm5hmdB8QxvQ6m58NfGAVVY4Vnxnjp/jXQeP/GCJpkiBv4QcYOF5\
                HJH+JrF+GPg23L72LIyqDgepHrz7e/656D4g+DojpjNGSicEE87fTp/nr15r0OJswx/9iU70uiO3jnNaHtaVqPY8Cm8Xyec/7pvv\
                H7khUfkKKll8LLFNJGJocKxx5iMWxnvxRXxNLMce6cbUui6Hu0M2w3so/uXsv62PfND8UXp0nC8MVU7ic4OeP5/yryPx94gvPtmd\
                3EhY49MZ/D9KKK+x41xNX6xR97t+Rhj0nxGk0t+3mjo/hl4ivWKqSuecNk5B3Yz1+v8AnOem8fa/exaWdjKFUNjjkbT6++KKK7+K\
                MVW/smmubp+iO/jmnHnpu39XR4S+sXbSMRLIoDEAB+gBxRRRXyNKrNwjr0R7tOnDkWnQ/9k=
                """
            )

        case .restarting:
            decoded(
                """
                /9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoK\
                CgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoK\
                CgoKCgoKCgr/wAARCAAVACMDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUF\
                BAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW\
                V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi\
                4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC\
                AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVm\
                Z2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq\
                8vP09fb3+Pn6/90ABAAC/9oADAMBAAIRAxEAPwD7u/ZC/wCCh+kTfs+fatQktz5FlJIsErMm2R0fahhJLPGzJuAzyHI5BLN+Rv8A\
                wWJ/4KQTSfHkX1l4eRPstz/pAWzYZjbZH5Z3AGH5YnwybhtO0E5Yt+xP7I//AAT58L2nwK+2uPt6XFmFWzEXMsUsTM2xkOUBExIG\
                SwLfNjBZvyD/AOCvv/BPDwtYfFy90zSdfUwF/Mgewd9rIqSL5hDbljUDyPmYbTtLBgoBGP09PELxbqcdZLSeURcYuLV4qVndNpu2\
                re7iuttrn5n4neLfCNf6aFL2vD29SKS5OV3V2+1++l03Y9+/4Iif8FGNW1kz6XLZ2zSXscQWEaiGxHEBGcPu/eliSBkg5RTIOcH6\
                I/4K6/8ABRrT7n4XHT9MtcRzQLcpb3dufLVBjEsisQ2cvJwCFKqF6Nl/Cf8AgiJ/wTt8EtbNqlsLKOY28rBnCMwIMgMaO6Ec7HYL\
                k/LOw5CLX0j/AMFhf+CdHhLUfg2ut6c8IuYbXErS2jM03lxxCR2JwXJVXGNy7hu+Uhiw/RPpZeJfi3T+jBl8nksYtwjG/LdrTpFO\
                2m6Wr2u7s+x/aA+LfBdHiHJFHIFJJws3FLW68t7PZdlZdV//0PzKuv8AgplLcXk9xFe6hZpJcSOlskiyBAWJGCYjwRzt/hztAGMA\
                rN8QfsU2d1rd1cRwXbB52JMYlIznn/lqO/sPoOgK/jnKvEXxRWWUFHKKKXJH/lyn9ldep+1ZJ448OLJcMv7Fkv3cNoQt8K293Y/f\
                T9lD9sb4p6t+znqejrLHG0Dwsk5wxXzDMfl+UFcFSRg4AOMdd35O/wDBY79qj4t2nx1eyOtGR4LuS4guXdxIpZpDsJVgCu5GzgAk\
                SNyCSxKK/vX6fHFPEH+uGTf7RLSUUrWVv3rWllp8vPuzLxdyrLIfTQwEVRjZ1P5V/wBOfLf3nrvqf//R4H/giF+2v8YbLxHaNJqk\
                kyXun3zoplVCm2Bm+YxooYl492VCkMSeuSfoj/grv+3R8Q5Phx4g06+0S3mj0G0ku5N05JunjlVSMurbAdoA+9hcr3BBRX7p9Kfi\
                3iKr9FHKassQ+acVzOyV7VVHWy/l0ffd3Z/SP7QHBYKfFXD0JUo2cbv3Y78y128/6sj8M/F/7a/xf0TxJd6bNevdMkmWnkvp1LFg\
                G6K4HGcevHJJySUUV/lvT8SON6FNU6eMkoxVkrQ0S0S+E/ojJsPhMPk+GpU6UFGNOCXuReiiktWrv56n/9k=
                """
            )

        case .progressive:
            decoded(
                """
                /9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoK\
                CgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoK\
                CgoKCgoKCgr/wgARCAAVACMDASIAAhEBAxEB/8QAGQAAAwADAAAAAAAAAAAAAAAAAAcIBQYJ/8QAGAEAAwEBAAAAAAAAAAAAAAAA\
                AwYHBQj/2gAMAwEAAhADEAAAAXzH1lx8JXYDC0tiMm1z7Moc8Ui9pCC+iYrNBq0oKAi1T//EABwQAAEFAQEBAAAAAAAAAAAAAAcB\
                AwQFBgIAJf/aAAgBAQABBQLJkdFzhdI31QoR+eELpHbStl7+U5IyI7icVBbHSc24OHbHfi+P46064auYXDbewezZf2dm1dAvY3L3\
                jFrrRuvd1M+Y5//EACwRAAEBBgQCCwAAAAAAAAAAAAEEAAIDBQYRCEFRcSUxBxIUFyEyQoGxwfD/2gAIAQMBAT8BqOqpP3xQyZdb\
                xGX73IbEJVsqC9Fw+9rZaZcml9ayEIIXDh5XdNNmqlOnd6YhZwcnchqR9NiDgQe1onuqL7bMglyJ5BCJc9Lvw3//xAArEQAAAgcE\
                CwAAAAAAAAAAAAABBAACBQYHESEDIzFBFRciMlFhcaGxwfD/2gAIAQIBAT8Bj+8b0i3CQCTnKWWf3bikV3lenVkVBYlkCFngegS6\
                l3KgUlhySOrUaGmy15gsHpIzNI9YwvKCqvjQelEJGzIk7PbHdDwn/8QAKxAAAQMCBAQFBQAAAAAAAAAAAQIDEQAhBBITQSIjUcEx\
                MkKB0XGhseLw/9oACAEBAAY/AuehPhy9IiR8msoYIzGRCfEdPxStNtJg+rYR37042EggGxVbIO1FaUp22/WuN0cDZCNO3tS20wpU\
                qzJbsbRRbxMdRMQPbtThwtkhsG5gGOtaLuJQVJ3SgkVmyRogZeP60MoF/VvafisOl50HWkWERRbaWRyifNsf77UcSsCVdVGv/8QA\
                IRABAAICAQUAAwAAAAAAAAAAAREhADFBUWFxgaGRwdH/2gAIAQEAAT8h70GUELhiPwfrAWrcQnZbjVLqCXeRwkk3Ly3exT9S5PJi\
                1ey6kNSwEUvSGWTg6GrV7xLxWfRBo2Qa83jILknAizqY9+cWl0CwCIaNTJaLvkyeM8YRCXh1nnW7xJSBWO8u8StS0Npe2Ni0c+s1\
                QVqN0Lj+r6g48SLpzQ1z0zvEUjRHmYvs84sIssx+IfM//9oADAMBAAIAAwAAABCpf32D3//EABwRAQACAgMBAAAAAAAAAAAAAAER\
                MQAhQVFhkf/aAAgBAwEBPxBzKB64rfcKUF4hiAJgUtDXR2HRZgyyFyGljIfOKw/00JRlZtFiARWqxrIiIw78+v3CWSs3aPc//8QA\
                HREBAAMAAwEBAQAAAAAAAAAAAREhMQBBUWGRof/aAAgBAgEBPxAbdgpJ2UiYiyph4kKPJmIqYAQc09l60UCM9Doeus461SMomufX\
                94gMY5MhgWP84lweKhjAoPhXP//EABsQAQEBAQEAAwAAAAAAAAAAAAERIQAxQVFh/9oACAEBAAE/EIasTLEoCskIj02cKiMSmabI\
                h7k3BlwTqRMpSDSoMGnYBk5ASFQgxZFN4wnMQyhMMqGAgIGTiNaigEo2onkadhRFA/1Eb7NRIIMvDEA4w6AXogZCIudBQqwNiMCN\
                8BQ+BPz4hBoislsycMzC70CyUxTXIFWCKJdHYA1tUcEQQFFMPPKCJJUJPmEDyudIImJoSG0Al5Saf+ia+AfAPoO//9k=
                """
            )

        case .progressiveGrey:
            decoded(
                """
                /9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoK\
                CgoKBggLDAsKDAkKCgr/wgALCAASABcBAREA/8QAFgABAQEAAAAAAAAAAAAAAAAACAcG/9oACAEBAAAAAbsRd8jB7QE2P6x//8QA\
                HRAAAgIDAAMAAAAAAAAAAAAAAwcCBAEFBgATFf/aAAgBAQABBQLkmXAmhbbI9m3SbNjEHIryjjn2+vagdklVvSs45kxvgu8pA7VK\
                ylLz/8QAIxAAAgEDAwQDAAAAAAAAAAAAAQIRAAMSEyFCMUFRgSIycv/aAAgBAQAGPwK3dvWAF0d+MGKL4EM3Unl0piz22crGJScf\
                Pqk1mWFB+A4+auwT9p2ae9PbyWGk+oEbCrzarTpNvl+aZLVwqMmMKe+cVdRmJGR2Nf/EAB4QAQEAAgMBAAMAAAAAAAAAAAERITEA\
                QWFxgZGx/9oACAEBAAE/IRkJS6OWTymuuuS96SlBFxsDMMObqcDZR9Xogdtb16wXxRToYXYX3U1rnyFuGvNnlx5a8kAokrGQl7IZ\
                mfwMczFKJh/X9vCncLQIVjuY+cPKLiYMHP/aAAgBAQAAABB1f//EABwQAQADAQADAQAAAAAAAAAAAAERITEAQVFhkf/aAAgBAQAB\
                PxAltikpMhRkShZiEx57ADPSaUl9AZGLMt3HJQthPhrwYGFoVs2TKSipIjuN9Q2HAwkVoYicTrqtpAgqqF6xTphRnkAoZkQMfH0e\
                LXKpBCIAbbjOQCO1QvBobf199//Z
                """
            )

        case .progressiveFull:
            decoded(
                """
                /9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoK\
                CgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoK\
                CgoKCgoKCgr/wgARCAARABIDAREAAhEBAxEB/8QAFgABAQEAAAAAAAAAAAAAAAAACAYH/8QAFgEBAQEAAAAAAAAAAAAAAAAACAcG\
                /90ABAAD/9oADAMBAAIQAxAAAAHbE7sikBZ1nSndH//QQVKxRCA0xk006v/RXq804+C0bgrs9//EAB4QAAEDBQEBAAAAAAAAAAAA\
                AAcCBAYBAwUSMxY2/9oACAEBAAEFAocSNY8XSTtlkTptRH//0IYOcd58tj1jdy7cepo3/9GO8Sd9Hc6f/8QAKxEAAQICCAUFAQAA\
                AAAAAAAAAQIRAyEABQYHMUFhcQQSMjSxIkJSYqFy/9oACAEDAQE/Ab67MVIIilllEvhqTiQ2vu0k07oLP2ZXWKYgA9Ob5eJiYfM5\
                dVBVdRoHKeWX3I/Hp//Qvq4y0EYrXDeW+uOzhpiczhK6Ti6+j1u8NRYHBi+M2lruTnKkHja2VBSVEu3yb85ZU//Rv67SL/B8Uue7\
                hOyvEOiOkU//xAArEQABAgQEBAYDAAAAAAAAAAABESEAAgUGAwQxcTZRYbESExYiNFKRwfD/2gAIAQIBAT8BvG56HgW2cWZBLMP7\
                Ud19viZYN0UCS6AG/BVECndQ3VQQyjL1ugTYEhOHKWD+YH7dhH//0L/sapmhBQ5+o6OE5a6gKjs8Gzqr6gYnVXBBCadG3HKUOIyl\
                h1mXKyBFYOnSP//RvvhvH2l7GJeJMbf9CMt8eTYR/8QAKBAAAgECBAMJAAAAAAAAAAAAAQIAAxESISJBE2GxFCQxQlFxcvDy/9oA\
                CAEBAAY/AgiUbtgDetgducPZ0ugY61ytfPrAMaeG/wCp/9BarhRemVQX5bwvxAltWkXy3id2I0DLjtP/0aH3zmJ8m6Q+8//EACAQ\
                AQACAgEEAwAAAAAAAAAAAAERIQAxkUFRYaGBwfD/2gAIAQEAAT8hYoh594REHzyNAgEqaUeINPWBYEyNZArY4BwZ/9BQtrAKwsaL\
                ekvrCZbBaZqAaJJupkRwxrdhVrWf/9H38Pz+3PZ5/9oADAMBAAIAAwAAABClf//QrX//0dF//8QAHhEBAQADAAIDAQAAAAAAAAAA\
                AREAITFBYRBRcaH/2gAIAQMBAT8QAEpoI3YAGxfRdW8b3VNAgSJTqncFEYDIXT1tca/njmf/0J9AwQ5o2bAQAFnzgkkBaNKMJ97a\
                lfQZiCnJTZs68VnLn//R+HeP8Rn/xAAcEQEBAQADAQEBAAAAAAAAAAABESEAMVFBofD/2gAIAQIBAT8Qcn6ORpupVW9sqOkraQHA\
                AQlQA4hgDwRuqMNIVki9zDw65//QBpjlDoWf0Ou004GUHsTmoOkIIiAQInQeLcbXW913n//R40/f5fyvDn//xAAeEAEBAAMAAQUA\
                AAAAAAAAAAABEQAhMVEQQXGh8P/aAAgBAQABPxBAgFkPEHASCCLl1lhQYrokKECUpBAKR7WQOO8+A8Aaz//QGmE3YShFRV4HiYe1\
                DewWJHE2BwFQicI66/ZGuaz/0fpPR3/qeXP/2Q==
                """
            )

        case .dot:
            decoded(
                """
                /9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoK\
                CgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoK\
                CgoKCgoKCgr/wAARCAABAAEDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUF\
                BAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW\
                V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi\
                4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC\
                AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVm\
                Z2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq\
                8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD6Uooor/Uw/pg//9k=
                """
            )

        case .optimized:
            decoded(
                """
                /9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoK\
                CgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoK\
                CgoKCgoKCgr/wAARCAAQABADAREAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAACQj/xAAmEAACAQIFBAIDAAAAAAAAAAABAgME\
                EgUHCRETAAYIIRQiMTJC/8QAFwEBAQEBAAAAAAAAAAAAAAAACQgGB//EACQRAAICAQMEAwEBAAAAAAAAAAECERIDBgciAAQIIQUj\
                MRMy/9oADAMBAAIRAxEAPwC6vCrUnwruTIkfHSQVbRRRUzV55njDIwJP6h35GbZWH8tudvfSg717jaHybfZHD4yQpMMhYAVADMQE\
                KwtDYSVmCFKSO5+c+hNFHtyr5wMhMEE/5YUNjjKMIsFNUB9tZah+JDat2pCFzSqqaOCCKuV2piKafkvhja1gtysL7ox9X9cJRCd2\
                LdA18duXoZdzcbDGixlWeChwtvrlYCjI9SppAipb0VPUt+He3e3vcaiVvqDZGmrlnaxXIos0sAwALFWSWgheXFGU8VtPXseuyUOI\
                S4xFDHNRRimqokV1uWIhWRyGYWu4Bf36W4Brxame/mxmpm0DmyLidgVPolz7ZScn6xgyVUEhg7iFBB6xPmx8tr3++TtFLQyGyclV\
                pK1NiwkMpqIVeQ5foBJbWG088Fw7NPFFNak6Rzu+IWsUl+syF3IQFYYixke0l2W59vyygHU2Q1Vj3FIQnIEyE3UmSQJuAh9rJqKO\
                DYVghWPUy+JHf60watRsZyZJcGRkYG2N1J/QREc78QACXcTYf//Z
                """
            )
        }
    }

    var output: [UInt8] {
        switch self {
        case .grey:
            decoded(
                """
                x9Xw/v/+/+nJvqChiExYZ026teX/9f/z/NLXoIV2YVdVdK/N2+/v//La4KWsgU07Qy49jr/B6fb068m/k4NiRFYcHyyNncG0183K\
                paufdkM9HzQzFmSWp7TCpr6pfmtdTCUYIBALW3N5iLOsqpN2VklBEwEBEgBRaIuTq6isqGxnQiEFAAAFAEyDnYuOs4uMf3czNRcA\
                DQYAcICmvbWooKJ8gGgtIQAAAx6Gj6i9r8LYtJFycTBJMxsRKoShr8fkx8DPqqpkcTIzQBY5oq265un/9ta0r3+CbkBVPUg=
                """
            )

        case .point:
            decoded(
                """
                vw==
                """
            )

        case .full:
            decoded(
                """
                v9TU5vm3/feo6+Zn/+VY/75W/LQ625wJ41wl01setlEGni8ZfEM5UGBmamtuVH+FcZ+cuPHF4fO7y/Ck//6O/eJ//uVJ/7w8/7I9\
                324PrV06r1NLezw6ZExnT11qRHaqZ3O0VY+4kv/Qpv/U0v/L5P2R7fGH/8xe/LFP57ol5oxTrohAimpcb19GTkVlaGp5OGqqRJ7Y\
                QJPeour6l/78xfvD6/+j5fOh/NWQ9LhX4J9OyJJMp3BdhlVOd0V7T16AVVCsRWTDLH3SN7TshOz+rP/ulO3xq/HNwPSVzNudvLxn\
                vLFPqnBKoVtCfkBXSzpfR1mKOW3CJ0/aJXr3HIfqa/H4a9T9o/LuwNHO1OGRs9WTq6xxr3tfj35WgUpZTU53Lkh/DzxyE0e3AWa8\
                AWDZJ3D5Y8T9hsjSi+vSjd2ptruwtKJ8vJ56mHBocEE5ckZeSDZrORJ9EjifADGtAlDMEWnfDnvjTar2Wrnnis3NlKbEqaKWk5Zm\
                lI1OnWtCbFMuZhwpQQpYEwdpHRljChSKAhnDCE7aCGTiY7XwV7K7m6G9rr2lsIx9uG5Gs3o+qFAwkzoeaQoVVxQnQQBgCxZbABJ9\
                AC2XAT/BAF61QoW2bbi3hqqrsJ98pIdqy4FYnVAyujEujzovYBsBPwQfLAQhIwBGAgpOAACMACeSEzLEVpG2dJ6RoKCDrqJzyHpO\
                3nMl13AJsj4SpysCkQATYwAAVQ8LIwRCIwBfBhyABDRzKj2oh4m3mL+eo6F8wcNh5ZU/2HwM73oY3ToBwxkCfiMLYxsOYBYkOwIZ\
                SgBeHxJlGTh8HmGYj8aLubihttaB8a9B5Z1V55Ag+GkA7mQDxF8AuxUAiAIIYwAFbQA9VBhKSzRXUVlzRlp6
                """
            )

        case .wide:
            decoded(
                """
                o96vw+Of+e5+/Ohr99Nk/7tN/qAl/4kN63QE3WYItFwXe1Qvd0xOX1BmaWB2RnCNX3+pfpLAkajOlPnN1/nD3Pew/vSS/+5o/d1P\
                +sBE76Q4zYkpwXUsmWg/hGBNXVtTcGBrZ22RTYCwWpnEaq7SbL7WrPrL0vvF1vu51fKp692T6cp+/7dm8aFSyYc/sXE8p15HaVZb\
                cFh1aWCVRW63VIbPVqnac8fmX+Hylvz1ovjp0fDQ5+mz2+OR69Z42sBo2KtaypNNq3dKkVNRcEVfR0p0QlSULGK8LnvZLKDpPMDy\
                X9rybe/6nPLuovnXtfG/yduo08eM5rRsup5cpIJdgWxgbVpka1RzMlqMHGOlJHC9LYTWO6HuKbX6XsH6cs7wetrkjvLNpfG0r9iY\
                zcKFsLF4ppJqp2VZfkxYTURkJkB8Gj+cJ0O2AEvHAGDYE37mJJXyJqH7RN3yid/kiOHIkN2vvdKYrLiGuJF3inNrhF5geUxdWTph\
                Pi9tESiAGC+bAkO8AV7aBn/yB5v/H6/+T63KYbHGhLi8oLKntJ+EtYpso3Nee11QbEhBcDU9SyRDNiBXEih3AC6UADGtAD/HAFfh\
                GWvzJ3r7Q53lZqDSjaWslKCMoI5xnn5Wq246qVkocz0eWyQeRw0lHQQ5FQpZFRZ8ACegADy7AFPKAGXXPm/i
                """
            )

        case .quarter:
            decoded(
                """
                uvTBzfW17/af/PKF/+lq/9dS/7098KAuyYEj6mkgvFkmh1Q1fFlPR2JpXW2FV3+eaZm1b7XFd9bOlOzLxPm/5vyr9vWR/+t5/dxk\
                +MdP9Kw6+Y8u5nMpy14uiVQ8fU9PY1FoVlx+WnGUrPXJvPW95Pen8PON/Oly+Nda/r1G7aE2wYEszGkpr1oun1Q+ilpYX2JzRm6O\
                VYCnYJi9crXNhNbWnOzTvvnG2Pyy7vWZ/+uB7Nxr/MhW+qxC55A1wXMwsF81hFRDhVFWfFRuX2CFTHWaqPbZtPbN2fi37fSd++qC\
                +Nhq+75W7KFH04I9qmo6rFtAX1VQglpqRGOFTm+gV4C4VpjOYrTccNXljOzjtvnV0PzB3PWo5+uQ/916+shk2q1Qw5FDuXQ+wGBC\
                iFZQbFRjYVt7TGiRR3ynj/PnnPPbr/XE1vGr1eeQ5dV507tlxp5WrX9Mt2dKcFhQdVJgNVd6WmCVJmyxNn3IO5TcSrDqW9Dxeuju\
                o/XivfnPx/K10eeczdmG2sVx2Kpc0I5PvHFKrF5OYFNcPVFuPFiFL2abNHqwkOzyo+3noO7Q2Oq3xOCc6s6FwrRysphjoHhZlGBX\
                c1FePUtuR1GJFFmjM2W/FnXWFYzpOqf1Xcj5deD3iu/tm/LbtevA1OCn3tKR2L57wqRmrIhZjmtUhFhYWU1mWEl3LU6MGFqhD262\
                ceD0juHoieLSvN65otSe0cKHpqh0kYxmm2xchlRbRkRhQz9yK0WMAk2nHlnDG2naBX7tKJn4Sbr8YdL5eOLvi+bdpN7CwNOpwMaT\
                wbJ9uZdor3xak2BVfExZQUFnNz16ID+SCkqoAV6+Xc/rgs/fktDJrMywn8OWxLF/rZdskHpef1tVc0NTMTNaWS1rFjOGFzuhAEe9\
                A1fTBmzmGYfzLaj5SMD2a9DqgtPWkcy7ocGinrSLr6B1qYZgimtTXk9NUDtRKjFeLSt1GSuWBzWwA0nGQL7ba77Pkb+5kruglrKG\
                raBvq4ZdiWlPjEpGYTJEQiJMGBxcBSJ4BSqTAjauAEbGAFrYGXXmMJbuRa7rXL7db8LIhLutnLCUr6N9qo9njHVScVpFaT4/cipC\
                MiBQCRtoExuKACamADq7Uq3EYa24lq6ihqqJq6FvqY9ZrnVHnVg5jzgwaCEuRRE2GwtGJhFiCBl9ByWZAzWwC0rECWXRF4bZPp7W\
                Va7IZ7G0mqqYsp9/mJJpnX5TpWQ9gEkwhi0qRhkuNQ88MQtREQ9uABuIBjCdZKOxZqSln6WPqKF2zphcuIZGsWwzpk8lki8ddBgb\
                aQgjLQMzNAhPABBqAxyGACydAEKxKF2/HX7GVpbDRKW2lKmhnqKGppdtqIpXwnZBj1wrnkAedyQYbBAcIAYqLwM+AAhZABRxFSiH\
                d6KijaKWuqSApaBnxpZM0IQ2yGojpE0Vmi4NjhcLVQgTWwIjMQc/NQ9aDBt1FyyNOUKhKV2uUX62R5azjqWma6mRsaF2s5Zd04lH\
                sHUxslscpT8PkCMKbg8OWAUcKQEwGARKCA9iGiN3o6mblaqQuqt6yqdh4Z5GyowvwXEcylQOvjYFnh4EdQ8LWAocUg43ORZSJSJu\
                IDOFI0qYUmalTYetcZ+rg66dyLKJ4Kpu5Z9W85E/7n0q0GMVskcIrSoDgRcHUA0VPwgoTQhAHxJWFCZsdrmen7qS2Lt82Ldj9K5I\
                /5wx/4Ee8WQQu0YHqC4GlR4MaxkdYx44OiZTOjFvQEOFO1yXY3ikhZmsfbGpwcCcy8OI77tu2LBV/6I/4o0q6nMV21cIqzoDkicI\
                ihwWXhUmZBM6MxxOJTFkv8qkvsqY5syC/8hp/75O86w355Ik+3UWy1YMwj4LnC4RlCkicS49YzZYQ0J0TFSJQm6aWoqma6uuk8Or\
                0dKf29WL9cxw/8FY5rNC+Z4t8YQZ0WgM1EsHqzcLjiwajCUqdiM+Wy1SYUFnqNutvtui39yM5dhz8c9Y/71B/6Mt/4Yf+GYV2E8U\
                uz8akzkqkD9FYUdgS1N8O2aRWYCgj52rfr60jdWxsOSl6ueR89539NNf/8RJ/7A085Ug/3kTwVsOwUcSgzwhdTczXTlKR0RgTFh1\
                tea/vOez2+qb8+aB/Nxm/8pP7bA89JUt2Hci2F8hok0qqEc7b01SdlZsUmKJanWgY5CygK69eM7DoeTAz/C05fOi7e2K/+Fx99BY\
                /7pD/6Ez4Icn+mwfvlgilEswe0ZEgUlgXlV3T2mJuevY0O/K2vWw4vKV/+R5/tFj5LpR/6JBzogysXAyn1pDh1JTf1piWmR5THCa\
                QIS3aJ/PWb3bit7bk/HWvffOtvm/7Pip/+yO5dVt7b5Z8qhR6JNHuX05sWo5kFlHj1JeS1R+X1+VWXOin+rrq+/d0fnByPWm/+WK\
                7dF047tj5qRS2I1BqXVDhFxYX1RoWFxyQ2aJSHOrRYbJO6LiT8DsX+HpmfPjj/XcyfjPxfu63e+e1dN667tm7Khj45RZyYFIsm5H\
                dVxUclRtPFeQPmKmMnaxjeH4mejrxPXQvPK16N6Z28mDy7JzuZxipYVRhW1TelRoZkx4XFODOV2aKGq9D37XNprpN7jwfNjtbern\
                r+zguPDS2/W+xumi0Mt+37JqzZ9nt4tdrXhMlmVLV1NYWE1xPlKUK16rHXK2edn+kuDxqu/WuOu6uNafzcCJrKp5nZNorXxYfmRa\
                YExwOEOAJEuLFFWiJGHFHXXeDJDtJa7zLc/wY+DrUuPksufWnO3CsOCmz8KCw6lvs5Vrl4Fhgm5QclxPSkpcP0V1PEyZHVmwGW26\
                W9D8e9fukeXToOK3mc2cu7eFoaF1nYplg3JVaVpYakJuTDp+K0KKDEyhEVjFAGvfFYbwDqT3O8X0R9bvYdjoktzboeLHudWrx7eH\
                pZ50uYpwqXdleGRUaFFTUkBgJDx5JkWdA1O1D2e/
                """
            )

        case .restarting:
            decoded(
                """
                s/fHv/S58e+f9uyE/utq/N1P/8I136Ek1Xsd3GEgn1MtiUo8ZUdOS05mbGGEX3iccZOthLC6gc3Do+TByfS16vek8u6Q7OF1/9JV\
                /b87+qkm7ZAa7XUYqGEgklU0c01MbUhnbE2Abl2XsPbSvfTF0/Cs/+2R6et19t1a6cQ//qUv7oEq02csmVg1mE5EWkxXdlRvWmiN\
                WX+mR5m5hbXGe9LMkOfKz/bA1fiw3PCa7eSA/9Ri8cFI+Ksy5ZMm1nkkvWUtgFc/jU9WeE5zQFWMX2WhsvXotfTdyvTG6/Gr8OuM\
                6d5v/MlU7K5F441Cv3RDpWFGiFdTWFZpQGCCRHafYIy5YaTQZL7ccdvfhe7dvvnVyfrG8PSu4emV+Nl7/MVi/69JxJg9vIE+m2xG\
                lVtUelRrX1mLV2SkOnW3du71rfDqrfPW2e+75+aa6dZ888Fhu6lUuIxTunRUeV9WgVVjPFV7JmCVJXawSY3IRKbdUb/qTdjtbOrr\
                q/bmxvnWtPa72uyi6dyL8Mdzw65b15dPsYBPkmtWb1ZkQ1B6W1qYSWewQ3jBgOP4kObvwu3dr+rCw9ugzseC2q5nt5VbuH5chmhf\
                ZFNkSklzNUmOOVSnGGm/HILSDJ3iO7XuP8n1atv2fu3ymPXgqfXBx+yn3tyQ0cZ7wKpnwZBcnnhZhGBfUkdtVEKBK0+aEl6vKm2/\
                aNr3ftztouLasd3Aws2dvLZ/zJpmqoFZk2taiVdfdEVnNTx4GDySE0WrA1fDE27WG4vkDKTwLrn3a834Y+Dzkejhr+jCpd+ntM6Q\
                ybd7rZpqrX9ecGZab01fRzVuQjCAGj+XAE2rGlu9VdPwWtLlltLQo8m0wrmSuqN1r4ZcjWxQiVRPWEJUSDVfKy5wHCyIATKiAEC8\
                AFTSGm7kKYrvPajzO7/xbM/pldTYqs+8usSjl7KKm5t1rn9ih2RWdUxTWDRYSR9lMxt3ASiPETWlAEO6UsXjesPYesDBgLelqaeD\
                nJFnlndPkVxDkUJCdTBHUCZTHx9jJxx5DyGSAi+uAEPHAFzcA3joL5jpP6/lTLvbgL/KlLqxsa+Wnp17toZlompUfVBJZDdDYiJH\
                QhJUIA9nAxiAACOYATGuXrDQX6/Fmq6wiaWUpZdyoINVt2s9h1ExbDUybyI3OxhCQRBRJAtkFBJ9ACabBDy1AlTNDG7ZJ4raJ5zV\
                UKbJZqu3nqmelqCCt45hsXhLjF1AgkI1aCgqQxcsRw49GgtSIA5rDBeDCCaZZ6W8d6Wyj6adoJ+DuJJjtX9Hw2YujUshhC4hcBol\
                SBAtKwk8IgZRAg5qECKHAjiiF067B2bJPH7LS5DFfJ24k6OlqKKMtplvo4hOynE4pFYsqjshfCAWaBAZNQsrOwhAIQlaAxJxASKG\
                f6Omd6WdmKiKpaRyxZlVv4U62GghyUsToS0QkRgRZg4WRwolQAw+FRVZDiV0ADeOK0unOmC2LHa7dYu2bJ+opqiUo6V6rJtft4lB\
                4HIqz1YZsDsOeSAIeQ8OTwceSgYzLAtMLBViHiR0d6ycrq6RrrR9ybBkyqRJ0Y4w0W4Z2VEMsjUIgyEIiRUKRxIaSxc3JyBRQCxr\
                KjyDMFKbWWipV36wfpSsj6qesrOKxq9w06RV15Q55nwizF4QxEIGsSgCgxUIVwoWPAkrPRJFJB1aISxqpcCetMKQ0Mh20cJa/LI9\
                8Zom2nkV2F0L3EUIqzMIjCYKWyIacCc5QC5UQTdrOkmBSGSWQ36kfpapdqumr72atsOH379u1bVT46c1/I8g6m0S5FAJsDcEqSMH\
                bxITcREnPx5DSCtZOjlprdOnutSYydd8/tBf/75B8Kcq9Iob13AQ61kL10YKmzcNeTIeczY9Vj1ZXUdxQ1qGVHeZV5Kllauqlr+n\
                vs2b3dOK8NFz48hY/Lk6/6Ak6X0V+18L3UcGsDMJjiIWbiAqWCxFPzhbPkZto+S25OOp3OGQ7dh0/chU/7Y87KMp54sb7W8St1gP\
                sEkSk0IjXURDUk1hQlx+ZHGTZoyjXaWtj7yyks6uttui5OOS/+V/8txm+8dI7q0u/I0Z8XAMv1gHv0YNojoebzYzUTpLTURhSFN2\
                nu7G2e262uuj/OSH/Nhp/shP/7U8/pwtx38gzWccoVYge04xZFBPaVpub2yNRIOkWJ61YrW+hsrCoNq+yOazx+6k8PKR8Ol4/9RY\
                /7o9/Z0n9oIZ22kVsVccqUsuekZCX0hYTVFvVGGHp/PXt/PL4PO04/Ka//B+6t9m5MBT46RE6Yk3rnEytl42e1ZGZVliRGV/WXie\
                XpC5ZavOVMLYhtPZluLWq+/P3/bA7fmq//GO/d5t/8hT4a8/5pY0x3sxnGY3eFZGZ1BYcVNsW16EWXChqvbknPbZx/bF7Pas+PWP\
                +eN418JlyKNUxolFqnNBg2FJe1hZSVhzPGKOLXWtPY3HU6vgbMPrX9fqj+fojvPkvvnV7Pq70fKd6+F92M1j5LRR35lHuX1GqWhL\
                dFlYdlNoQlh7RWOUM3SziPjtjffktvXUv++93uee0dWFzbhwrZxdrYBMfmtKeV9XcFVqTU2CNVKcFmS3O3zRFZzqL7r2Q9b2aun1\
                fvPzm/fj1PXE0+2m49+I3Mlw2atczI1ToG9UlltaWlJlYlBzOVaEF2CdOmy+c/Hzju/rlOvcv+TF0tqkvsiLqa13opJkq3ZQh2JO\
                UldeRU1xIUOIFUeiJVe9A2/XM47uN6v6Ksj7VN77ce76l/TpxfDIsuWpttWKzL9ywKJhoYNZlmJabU9gZ0lrVEl6Gk+OI1anEl7F\
                ZOH2bd/uh9rditXEws+is72JrKB7n4RooGxRglhNZ0pdMUBwJzqFDT+gE1DAC2XZC3/qFpf2O637S8f7VuT3b+/mtenHndumwcSD\
                o65slJdfenpZcVdZfUNfQj9qED99I0KZF0WyA0nH
                """
            )

        case .progressive:
            decoded(
                """
                rfW1yPaq4viT/vF8/+Fm89BP8786/6Mmzn0W0F4Wkkgniz47XkRTblBtW2SKU3ugapSvX6+9jsrNn+DOvPDBxvir//qM7fFx/t5c\
                /sRF/qIu/oQhvmoep1chlksqgUg9WU5bclt2TW+Qu/e/1/i19vqh//SK/+Zx+tVZ/8BB4aQv4YEisGQjrkwzkkNHcUldbFV2TWiR\
                U3+oTpi6aLPKbc7Ws+PWtPHL4fi2+PmX//F9/95m/sVO7aU30Ygq3m4pxlstflA2fE1JelJmWV2BWG6ZmvvSvPzLzv275vml//GI\
                /t9r48NPzaY/6Yk6nG4+l1ZMfk1daFNySl+IMnGeRIa2ZaDSXrvjddfpeunox/Ld5PfKy/iu9/CT+9564cdh56tJ5JA913Y+qWRE\
                ellPe1ZiT1l9VWGWLGyrqPjhnvfbr/jPwvW5+O+Z/t164L9e36JOq4ZLum1QgFhbalBqTFV9K2CURm+uPoXIPKDiZbzxTtj0e+rx\
                pPLorvXXzfS9zeuj9tqI3MRvwalWupBJv3lKkGdSillgXFV0LFqNTGClL2e7Yu3rfOvmmercxubG1eGkutGG0LVszphcu3lWfGJY\
                YVJhXUtuSE5+MFaaJGTAFnrbPJjrKLX0UdL3e+b0k/HrivPbqO3EvuKr5dOSxbx4t59dtodPmHZOdWRXTFBrNEuAJlWWJFuuBl7I\
                btzved3ood/astvDutKjxr+HraJwmYZge2tZe1ZZX0hhLUFvK0OBB0qdBlbECGreKofrJKTzMcH2S9j0eujrfOzbreTErtes0sWU\
                tq17x5BginlRemlNaFdXY0NtQT6DF0iYIU6xEU/Na8fshszgnNfKodOxpsGVsah9uYhog25bfFtUbklUWTlbJjJrCjSFATqfCkS5\
                AFbPAG/hLIrtIKbzUsDyX9bpi97Ypdm+lsmmmrCOopd2i31epWZPilJKRkFSMzRnOjB9EzSUATitADzISLfdY73Rg8q6ocahnrGG\
                m5Zun3ZbmVxOeklIdjhJTipQPSNiCCR+ACqWADOsCkPAAFvWIHXiDJHoSazmXMPdiczLjsixjLiXtJ59sYVlhm1PdlVCaz89Xy9E\
                RSRXBR9uASGHCyefBi+4OKzCdq+6l7aqg7KToKN1pItctGtHoU46hDU1ZiM3NRlANhRRERNrGxiEACGcADKyAEvIEmXSPYPUVJvQ\
                Wa/Id7a2iLCciaOAnI9ioXhJnV41kkcqizEoayAuRxI9Ig1UARFxABqJACmbdKivhamnjKyYqaeBpJtjoIVJtGY0mEgngywjgxkl\
                QA8tPAk9KAhVDA5vCxqMASylIkW6MF/DHnvCUpK9f6S1c6qlrKWLq5luqIdNzHAzpVUhhD0YgycXaBYcOQkoNwQ9AQhcCxN0EyeF\
                fKuidauYs6yEt6ZssJpPw4Q2tmUgxUgVly0ThRkUbAoYSQMkIQM6MwxXCh57CTKXE0msOWK1LnyyU5Gtk6KmoamWs6d+x5thwYY+\
                1W0kylITrDgLmSELZhEOTAgWQwQpDwVILxFiHih3d7Gbl7GQobF6w6tgyaFE840r6HAWu1MLnDYLhyALYxENaAkYLwgsKhFJPCRu\
                OTmLLFKgL2uqY4WqbJmlnKidu7CNwbB2xaRZ5Iw27XMdz1kNuT8FqCcFnRcHZA8MRwsdIgw6GBdVLi1vsLyapLuPxbt51rdf47BC\
                /p8p/4YU1mgKw0YMnS8MfyMNfRwXQxkrSh5GPy1mJkKBRl+YTHqkXpaojKqkuLebu7+K3MBy/bRW/5s2/YIe4GoQ1FIIoDkGsSgH\
                ax0KThkYPBsyMCVPUjZtvMyfycyV3s2A6sho7b5L/a0x/5QZ6XgO4lcQtEASpTMUkywfVS0zVTJLOT1pO1GEUnCbZo6pYaqsh76o\
                pcqc5NCL7dB18sRb+6o9/JIl4XwV12MN3UkLoTcLhy0PdioedC04bTVTUkFwuuKq1OOh4uaQ+N57/8xg/7ZD95wl6oIX5moXtVQb\
                p0AjoDswZERCUk1abVR3UmeSXoereaS4ocC3mdSwvt+i0eSS/+GA/tNo87tL/6Qy/Y4e4HMUwFUSykMVrD8ddj4ub0NLUkhjQk92\
                xPC5tfGy3vSl5eyP+9py/sNV/6g28I8l8nkiyGQmmk4zdElCZVRWd15tZ2aHanmibpe9eLTJeNDIneTAr+6z8fGj4+yQ/t94+Mla\
                +7RB+6Ar9oUg02QgxlElo0swZUpEU05iWFV4SF6Hl/bOsPfI9vi95/Om/ueD8tNl57hM/5471YYwtXAzkF1DbVZWVVxtY2WEOXOa\
                Y4ezSqHQdb3edNrdoe3YvPfPyPi/2PKm9eaK+NRs9MNS57I88JgywHczvl87llFJdkxgblB+X1uUP3Cjn/fdpffX1PbL2vG04OiQ\
                59Z04bxf46NPuIlEvHNGoGJUZlpoaVt/QmWWVHWsP4rEVqPgaL7tfNrthO3pn/fiuPnR5fO3z+ib4Nh73sdh6bdM0J5CoXxClGRL\
                l1NbWU5xXlSOPmGkJna0avLmqfHetu/O3ui44dyax8uC1LVwyp1koYNdkm1edF1oYFR4TFONSlykDW69NYPVIJzrMbb2UdD3c+Tz\
                e/DsrfTc0O/EvOWo69SIycJt2a9atpVPnXVNdl5UbVFkRE94KlqTOGaoM3O5g+zuiOrloebUu92+xs6j276Kzqx0w5Voo3pllGRo\
                bVVySkyAGkiTElCpJGPDGHraC5XuFa/6NMj8T9z4d+rvjfDgsu3MyOGw0c2O0rd0r6Biu4ZXpGdSXFJXWUhmNUl8N1aXG2KtEW7A\
                U+P0YuDshtrbjc/Gy76suK6OsqFsmYtck29cbVliZ0twLEGAGTuRAUKlEVe8AHDTAI7qC6n3QcL7X9b3XObtcO3foevNw9yzt8KP\
                xKd1s4tlkm9Zb1JRbkBUSTljLTt6AEebBVW1DWfK
                """
            )

        case .progressiveGrey:
            decoded(
                """
                qdPf/f/0//Lu3Jl8Y3hlVVl1l5Gx4urE2/Lz7fL94ufOl36JYEFmbm96qLfv/pTN6t34/en3vsKNk05FVz5RUV54wtfmlqbDws7m\
                +ea7qJZkS0gzNSNTXnCtpb5coMC7t9C6sKyWb0tNLg4sEkk6a4S3r1B9i7mkrsyzgF5dQxglASIAKVJtiYCvR2qInKyduo+BdjU5\
                HBkAABsMG1dacoJXXo6eqZudfXVqXDIEAAoBAAMRJldzjEVrl6qOk6uRi05HPBITAAAAGw8wdnh4YGWkscOzmKONZ0MpOBgAAxsT\
                KVtZfZCDmpO1xbnEy55tc0waFxcOLDMtbXyZrH6Yts/K4uLSvap3Y1pOKzE5N11glpy6isG95/bo9uTOmotrW1Y1NF1SVpSdxtyo\
                tPD/8/7+49yksnhpY0JCV1FwoaTJ/7+/7///+P/58NaidHpXSkVNf3mtrvDkwrvZ/+7+/9zUwK58eGpTSFRwbpOp2/26ydPa/vD3\
                8MCohpp7RklTYF17pcLB16CyuePW/ePC2qacbUZLJipbWV6Sqcvd
                """
            )

        case .progressiveFull:
            decoded(
                """
                ou7Vx96U5eaE7OVk/O5S/dVA/8I27oce2mkKtm4VwTkwlkIXXTE6clBdb1V3Z3ymSKC3Yp3RmuHlsfKw0/+9/v+a+ehq/+RQ/c5D\
                /7Qk6nEgrnEzuWM6i1BQakZLaFVfOXSrW36yYrLPWKrNsP/YqP7Pxfi36OmN++h+9vdx3Ldq5qFd3nk8sIdQlFlFk2lkeECGUHej\
                XoShMnW8OIztZcf7juzsmP/etf+3z/vF3v+D9MKNyNlvx7dPs4NLs4Fmf0JmZEx+NGmEVEuoMmXDQY7qT7HkO9H3YdX9fv/cxejp\
                t+uizfCct8mJv8Vwro9lwX5omms/b1NzVjNyN1KFFk2uFVapK4bzN4T+R6bvT9f/kNbghfH8l/HZscyqt9KJoJZtrphPoW5miGZF\
                Wj1lNEmHLDSUCCWkH2jdBnLLEqD/JZz5Sq79iND/jtrOhtWqqbGVqb50m4JwiHJheD1LckBARRxiNSlyIg2DACSwACzGBUHgHnn8\
                H6j/QZ3uecLNedHYhc6aj8Cbtnp+nm1rpkdXdkkkTCRQUC4vKwBkJwB9GROgAC2mAEG2ClvwCnnXR5jOWp3RgaS7k6l+lYpql3tn\
                uXRJgjhGeSM+YTMWUwFIJwBKABVaCAB0AA2VAEmuAEfJJ1nRV7C+gMCwm6yVj5V3oJR5o2swsVRCm1QbmzQPfggoQgAtPwAiIQRe\
                AgJlAAl9EiebASzFF2W3cKy/l6yrn7Cdwbd9yag7wG4l0VYyuzwLqBsemxsAXAAAVgAZLQA/FgpDJQdgAS2NLTOnPV+tipuum6l/\
                uKSHwJ1ExKtS7ok+7WUDz1cApj0AtAkHdQAVYgEJWgQUIQFHFzBXNBeJRjiKVWC7iZuqwcqSu8B458FE8Z1R/6wn+GsSxG8DwkcD\
                lkECoSEMWREGWAA4Ugk9TitTVjmGMFOOTXScntWtuO6LysGC+9pp/7FX/aAy+5Ml/G0F4D0ArDcRkjwFhTMjdzs/cTNoaDVzTV+J\
                Q4KHa4mup9Kfv9Wj9/93//xv/sdG8K5L/40V/4wj01QCxTwArEIBiioyYSIuTypmWGdyS1J4YIuUd6O4o/e6xv+g5vuZ/fWG/+F2\
                /7ho8ctF7aMiyocYrWIIuU4Vc1MzXEFFc2Z3bVOYR3CxcpC5f7q2v/Lgvv/g6/PC2+uj5P+G6dxz57Nc/5MjzIsdtHEzj0gxg1Zl\
                VVlQSmaMYnigYHuqao7WXqje
                """
            )

        case .dot:
            decoded(
                """
                pdOm
                """
            )

        case .optimized:
            decoded(
                """
                xuTMz/6579yy6fmR/9tu+sBc/p0a8pcq0F8q3FYTmzoKiEYraTpUbERSblt7UYuGn/Tnwf/H5v+S6P+d9fJi+Nlk/9dF/ZpEzI8V\
                wIQYrGIhf0I7XmdreHFpS3CnZZu0mO/Nsvzvx/q35f6s/+eC/uRs/tA807oz2m8+sHBQrHhHcGRsY1SIYmqWNWa7MZi6oP/swv/j\
                uvzoy/+58emj3MOM27J6vY1Fo5ZhumFGblFdfGBTYllzKVqCSWbTNJzHcuv9juD8m//Nx+fJ4vyfyOWDwr5j0pBampBHelZOWEFa\
                YVuAQEGYHUmpDG68JprKU+v4ftz2gf/wsffbuOS1v71ywLJ6r519oVVCYkxGa094MVBoMzSoKznCFWbHAGn1QrL7ZODbg7/WkdLA\
                pLqht7CGo4Nfr3xPlkQ3ZTFbZD9tJQl2GD98AzSNBDvSAGDUTK/9VcHpebOvgryyqaZ1nKxvnJFOrVJRiEtCUjsvOxRGLgVFAiOK\
                ACF3ASCuAFjRX7nKe5y/g6ylh7aepI2Iln10lGpSpTYflTE7WBclYQEyHwZEKgRkGACBAxqAAEjLXJO9iYy0j5aPmpV4vn9iuHRP\
                s2EtmT4TpS4EaggWUgIHTAAbGgRBIwBmAANsAxyZhq6wlrOjnq2do5lyt6NCwIY2u3ovmj0fmBYEiwgAThEPVwEtQwE+LABXESde\
                HjiXja6qmauLvruFvJ5I56Mtw3U84WcQylsOlx4AqyALkwQKWwgPNgtFORleLB16QCSUlraUx82Rub6R7Kl14bxA9Z80/20SzlIA\
                41UAujMDfx0PbwMQRwAXVRZMPzFJMEmDrLa41+ybyMB04MV2/8gu/pk094si/2UC5mMTq0QCqhYdmTgmeDgbYRJdOkZqV1Juvdyw\
                wNms5t978vdf/sxS/q098bI28XIo6oUbz2UAqykVl002YzdDbExWUFhbTFKolvTAxPfJ4/yi//py9etU/+NX860r6aMz92YWwFIU\
                pV4fgEVGdk5DeWFha3CkQH+U
                """
            )
        }
    }
}
